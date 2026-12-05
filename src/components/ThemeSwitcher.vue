<script setup>
import { onMounted, ref } from "vue";

const isLight = ref(false);

function applyTheme(light) {
  isLight.value = light;
  document.documentElement.dataset.theme = light ? "light" : "dark";
  localStorage.setItem("cine-shelf-theme", light ? "light" : "dark");
}

function toggleTheme() {
  applyTheme(!isLight.value);
}

onMounted(() => {
  const savedTheme = localStorage.getItem("cine-shelf-theme");
  const prefersLight = window.matchMedia(
    "(prefers-color-scheme: light)",
  ).matches;

  applyTheme(savedTheme ? savedTheme === "light" : prefersLight);
});
</script>

<template>
  <button
    type="button"
    class="inline-flex items-center gap-2 rounded-full border border-[var(--color-border)] bg-[var(--color-panel)] px-3 py-2 text-sm font-medium text-[var(--color-text)] transition hover:border-[var(--color-accent)]"
    :aria-label="isLight ? 'Switch to dark theme' : 'Switch to light theme'"
    @click="toggleTheme"
  >
    <span aria-hidden="true">{{ isLight ? "☀️" : "🌙" }}</span>
    <span>{{ isLight ? "Light" : "Dark" }}</span>
  </button>
</template>
