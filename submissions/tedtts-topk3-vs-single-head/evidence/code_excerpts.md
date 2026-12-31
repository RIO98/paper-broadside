# Code excerpts - github.com/Simon-leong/TED-TTS @ 36ffc3e2de346156baa7d60a1749ca4a9365625b

Source: https://github.com/Simon-leong/TED-TTS. README states Apache-2.0. Only the lines cited in the submission are reproduced.

## indextts\gpt\hmm.py lines 113-198

```python
  113:     def _select_best_head(self, prior, attention_heads):
  114:         """Step 2: pick the attention head that best matches the prior.
  115: 
  116:         Args:
  117:             attention_heads: shape [num_layers * num_heads, B, N].
  118: 
  119:         Uses a dot-product score (overlap with the prior).
  120:         """
  121:         # attention_heads: (K, B, N)
  122:         # prior: (B, N)
  123:         # scores: (K, B)
  124:         scores = torch.sum(attention_heads * prior.unsqueeze(0), dim=-1)
  125: 
  126:         # best_idx: (B,)
  127:         best_idx = torch.argmax(scores, dim=0)
  128: 
  129:         # Gather best_head: (B, N)
  130:         b_indices = torch.arange(self.B, device=self.device)
  131:         best_head = attention_heads[best_idx, b_indices, :]
  132: 
  133:         return best_head, best_idx
  134: 
  135:     def _select_best_head_loglik(self, prior, attention_heads):
  136:         """Step 2 (log-likelihood variant): score = sum(head[j] * log(prior[j])).
  137: 
  138:         This is the negative cross-entropy between the head distribution and
  139:         the prior.
  140: 
  141:         Returns:
  142:             best_head_norm: normalized best head, shape (B, N).
  143:             best_idx:       index of the selected head, shape (B,).
  144:             best_head:      raw best head, shape (B, N).
  145:         """
  146:         # Guard against log(0).
  147:         epsilon = 1e-10
  148:         log_prior = torch.log(prior + epsilon) # (B, N)
  149: 
  150:         attn_norm = self._normalize(attention_heads, dim=-1) # (K, B, N)
  151: 
  152:         # Optional top-K pruning by per-head std along the N axis (disabled by default).
  153:         # Keeps the top `std_head_topk` heads to reduce subsequent scoring cost.
  154:         if self.enable_std_head_prune and attn_norm.shape[0] > self.std_head_topk:
  155:             # head_std: (K, B)
  156:             head_std = torch.std(attn_norm, dim=-1)
  157:             k_keep = min(self.std_head_topk, attn_norm.shape[0])
  158:             # topk_idx: (k_keep, B)
  159:             topk_idx = torch.topk(head_std, k=k_keep, dim=0, largest=True, sorted=True).indices
  160: 
  161:             # Select each beam's own top-k heads.
  162:             attn_norm_perm = attn_norm.permute(1, 0, 2)            # (B, K, N)
  163:             attn_heads_perm = attention_heads.permute(1, 0, 2)     # (B, K, N)
  164:             gather_idx = topk_idx.permute(1, 0).unsqueeze(-1).expand(-1, -1, attn_norm.shape[-1])
  165: 
  166:             pruned_attn_norm = torch.gather(attn_norm_perm, dim=1, index=gather_idx).permute(1, 0, 2)   # (k_keep, B, N)
  167:             pruned_attention_heads = torch.gather(attn_heads_perm, dim=1, index=gather_idx).permute(1, 0, 2)  # (k_keep, B, N)
  168: 
  169:             candidate_indices = topk_idx
  170:         else:
  171:             pruned_attn_norm = attn_norm
  172:             pruned_attention_heads = attention_heads
  173:             candidate_indices = torch.arange(attn_norm.shape[0], device=attn_norm.device).unsqueeze(1).expand(-1, attn_norm.shape[1])
  174: 
  175:         # Score every (remaining) head: shape (L*H, B).
  176:         # head distribution * log_prior, summed over N.
  177:         scores = torch.sum(pruned_attn_norm * log_prior.unsqueeze(0), dim=-1)
  178: 
  179:         # Reject heads whose center of mass is below 1 (i.e. unfocused / near the start).
  180:         center = torch.sum(self.indices.unsqueeze(0) * pruned_attn_norm, dim=-1) # (K, B)
  181:         mask = center < 1.0
  182:         scores = scores.masked_fill(mask, float('-inf'))
  183: 
  184:         best_idx_local = torch.argmax(scores, dim=0) # (B,)
  185:         b_indices = torch.arange(self.B, device=self.device)
  186:         best_idx = candidate_indices[best_idx_local, b_indices]  # map back to the original head index
  187: 
  188:         # Gather best_head: (B, N)
  189:         best_head_norm = pruned_attn_norm[best_idx_local, b_indices, :]  # shape (B, N)
  190:         # Compute the raw best head only in debug mode.
  191:         if self.debug:
  192:             avg = torch.mean(pruned_attention_heads, dim=-1)
  193:             avg_best_idx_local = torch.argmax(avg, dim=0)
  194:             best_head = pruned_attention_heads[avg_best_idx_local, b_indices, :]
  195:         else:
  196:             best_head = best_head_norm
  197: 
  198:         return best_head_norm, best_idx, best_head
```

## indextts\gpt\hmm.py lines 228-259

```python
  228:         # 1. Predict the prior.
  229:         prior = self._predict_prior()
  230: 
  231:         # ---------------------------------------------------
  232:         # Step B: prediction and selection.
  233:         # 1. Predict the observation distribution: \hat{o} = prior * Gaussian.
  234:         #    This tolerates small uncertainty around the predicted position.
  235:         # ---------------------------------------------------
  236:         predicted_obs = self._apply_gaussian(prior)
  237:         best_obs, best_idx, best_head_or = self._select_best_head_loglik(predicted_obs, candidates)
  238: 
  239:         # ---------------------------------------------------
  240:         # Step C: Bayesian update.
  241:         # 1. Likelihood P(o|z) under a Gaussian observation model is
  242:         #    equivalent to Gaussian-smoothing the observation:
  243:         #    \lambda_t = best_obs * Gaussian.
  244:         # ---------------------------------------------------
  245:         likelihood = self._apply_gaussian(best_obs)
  246:         # Mask the likelihood so positions before the previous alignment are zeroed.
  247:         last_alignment = torch.sum(self.indices.unsqueeze(0) * self.belief, dim=1) # (B,)
  248: 
  249:         # Zero out positions strictly below floor(last_alignment).
  250:         mask = self.indices.unsqueeze(0) < last_alignment.floor().unsqueeze(1)   # (B, N)
  251:         likelihood = likelihood.masked_fill(mask, 0.0)
  252: 
  253:         # 2. Posterior = prior * likelihood (add epsilon to avoid zero).
  254:         posterior = prior * (likelihood + 1e-12)
  255: 
  256:         # Normalize the posterior.
  257:         norm_posterior = self._normalize(posterior, dim=1)
  258: 
  259:         self.belief = norm_posterior
```

## indextts\gpt\model_v2.py lines 755-766

```python
  755:             text_last_pos_per_beam = text_last_position_array[attention_phase]  # [B, ]
  756:             
  757:             
  758:             if self.hmm is None:
  759:                 self.hmm = StreamingHMMAligner(num_beams=B, num_text_tokens=Sk, device=all_layer_attn.device, enable_std_head_prune=False)
  760:             
  761:             # Pass the processor only when attention-map recording is requested.
  762:             processor = self.attn_map_processor if model_kwargs.get("save_attention_maps", False) else None
  763:             hmm_center, hmm_idx = self.hmm.step(all_layer_attn, attn_map_processor=processor, **model_kwargs)
  764:             # Stash hmm_center so IntraSegmentDurationController can read it.
  765:             self.hmm.last_center = hmm_center
  766:             suspect_twist_pos = (hmm_center >= text_last_pos_per_beam + 0.5)  # bool tensor
```

## indextts\gpt\model_v2.py lines 895-918

```python
  895:         elif method == "max_topk":
  896:             all_attn = torch.stack(output_attentions, dim=0)  # [num_layers, beamsize, num_heads, seq_len, seq_len]
  897: 
  898:             text_last_token_position = model_kwargs.get('text_last_token_position', None)
  899:             text_bos_idx = text_last_token_position[0]
  900:             text_eos_idx = text_last_token_position[1][-1] + 1
  901:             all_layer_attn = all_attn[:, :, :, -1, text_bos_idx:text_eos_idx] # [num_layers, beamsize, num_heads, seq_len]; last token only, text region only
  902: 
  903:             L, B, H, Sk = all_layer_attn.shape  # L: layers, H: heads, B: beams, Sk: text_len
  904: 
  905:             # ==== Pick the top-k L*H heads. ====
  906:             all_layer_attn = all_layer_attn.permute(0,2,1,3) # [L, H, B, Sk]
  907:             all_layer_attn = all_layer_attn.reshape(-1, B, Sk) # [L * H, B, Sk]
  908:             scores = all_layer_attn.mean(dim=-1)
  909:             topk_scores, topk_indices = torch.topk(scores, k=3, dim=0)
  910:             topk_indices_exp = topk_indices.unsqueeze(-1).expand(-1, -1, Sk) # (topk, B, Sk)
  911:             topk_attn_per_beam = torch.gather(all_layer_attn, 0, topk_indices_exp) #  (topk, B, Sk)
  912:             attn_seperate = topk_attn_per_beam.permute(1, 0, 2)  # [B, topk, Sk]
  913:             
  914:             head_importance = torch.mean(attn_seperate, dim=-1)  # [B, H]
  915:             # Pick the top-k heads.
  916:             topk = 3
  917:             topk_heads = torch.topk(head_importance, k=topk, dim=-1).indices  # [B, topk]
  918:             topk_values = torch.topk(head_importance, k=topk, dim=-1).values  # [B, topk]
```

## infer_single.py lines 95-99

```python
   95:     parser.add_argument("--use_random", action="store_true", default=False)
   96: 
   97:     parser.add_argument("--method", type=str, default="hmm", choices=["hmm", "max_head"],
   98:                         help="Modes 3/4/5: segment-switch detection method.")
   99: 
```

