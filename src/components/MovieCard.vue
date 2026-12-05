<script setup>
defineProps({
  movie: {
    type: Object,
    required: true,
  },
  priority: {
    type: Boolean,
    default: false,
  },
});

defineEmits(["show-details"]);
</script>

<template>
  <article
    class="overflow-hidden rounded-xl border border-[var(--color-border)] bg-[var(--color-panel)]"
  >
    <img
      :src="movie.poster"
      :alt="`${movie.name} poster`"
      class="aspect-[2/3] w-full object-cover"
      :loading="priority ? 'eager' : 'lazy'"
      :fetchpriority="priority ? 'high' : 'auto'"
      decoding="async"
    />

    <div class="p-3">
      <div class="flex items-start justify-between gap-2">
        <h2
          class="line-clamp-2 text-sm font-semibold leading-snug"
        >
          {{ movie.name }}
        </h2>

        <span
          class="shrink-0 text-xs text-[var(--color-accent)]"
        >
          ★ {{ movie.rating }}
        </span>
      </div>

      <p class="mt-1 text-xs text-[var(--color-muted)]">
        {{ movie.year }} ·
      </p>
      <p class="mt-1 text-xs text-[var(--color-muted)]">
          {{movie.genre.join()}}
      </p>

      <button
        type="button"
        class="mt-3 rounded-lg border border-[var(--color-border)] px-2.5 py-1.5 text-xs text-[var(--color-text)] hover:border-[var(--color-accent)]"
        @click="$emit('show-details', movie)"
      >
        Details
      </button>
    </div>
  </article>
</template>
