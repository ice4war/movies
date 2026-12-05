<script setup>
import { computed, ref, watch } from "vue";
import MovieCard from "./MovieCard.vue";

const props = defineProps({
  movies: {
    type: Array,
    required: true,
  },
});

const PAGE_SIZE = 18;

const search = ref("");
const selectedGenre = ref("All");
const selectedYear = ref("All");
const visibleCount = ref(PAGE_SIZE);
const selectedMovie = ref(null);
const detailsDialog = ref(null);

// Normalize titles once so searches only check movie titles.
const indexedMovies = props.movies.map((movie) => ({
  ...movie,
  searchTitle: movie.name.trim().toLocaleLowerCase(),
}));

const genres = computed(() => [
  "All",
  ...new Set(
    indexedMovies.map((movie) => movie.genre).sort(),
  ),
]);

const years = computed(() => [
  "All",
  ...new Set(
    indexedMovies
      .map((movie) => movie.year)
      .sort((a, b) => Number(b) - Number(a)),
  ),
]);

const filteredMovies = computed(() => {
  const query = search.value.trim().toLocaleLowerCase();

  return indexedMovies
    .filter((movie) => {
      const matchesGenre =
        selectedGenre.value === "All" ||
        movie.genre === selectedGenre.value;

      const matchesYear =
        selectedYear.value === "All" ||
        String(movie.year) === String(selectedYear.value);

      const matchesTitle =
        !query || movie.searchTitle.includes(query);

      return matchesGenre && matchesYear && matchesTitle;
    })
    .sort((a, b) => {
      const dateA = Date.parse(a.updated ?? "") || 0;
      const dateB = Date.parse(b.updated ?? "") || 0;
      return dateB - dateA;
    });
});

const visibleMovies = computed(() =>
  filteredMovies.value.slice(0, visibleCount.value),
);

watch([search, selectedGenre, selectedYear], () => {
  visibleCount.value = PAGE_SIZE;
});

function openDetails(movie) {
  selectedMovie.value = movie;
  detailsDialog.value?.showModal();
}

function closeDetails() {
  detailsDialog.value?.close();
}
</script>

<template>
  <section id="movies">
    <div class="mb-6 grid grid-cols-3 gap-2 sm:gap-3">
      <label class="min-w-0">
        <span class="sr-only">Search movie titles</span>
        <input
          v-model="search"
          type="search"
          placeholder="Search titles…"
          class="min-w-0 w-full rounded-xl border border-[var(--color-border)] bg-[var(--color-panel)] px-2 py-3 text-sm text-[var(--color-text)] outline-none placeholder:text-[var(--color-muted)] focus:border-[var(--color-accent)] sm:px-4"
        />
      </label>

      <label class="min-w-0">
        <span class="sr-only">Filter by genre</span>
        <select
          v-model="selectedGenre"
          class="min-w-0 w-full rounded-xl border border-[var(--color-border)] bg-[var(--color-panel)] px-2 py-3 text-sm text-[var(--color-text)] sm:px-4"
        >
          <option
            v-for="genre in genres"
            :key="genre"
            :value="genre"
          >
            {{ genre === "All" ? "All genres" : genre }}
          </option>
        </select>
      </label>

      <label class="min-w-0">
        <span class="sr-only">Filter by year</span>
        <select
          v-model="selectedYear"
          class="min-w-0 w-full rounded-xl border border-[var(--color-border)] bg-[var(--color-panel)] px-2 py-3 text-sm text-[var(--color-text)] sm:px-4"
        >
          <option
            v-for="year in years"
            :key="year"
            :value="year"
          >
            {{ year === "All" ? "All years" : year }}
          </option>
        </select>
      </label>
    </div>

    <p
      class="mb-4 text-sm text-[var(--color-muted)]"
      aria-live="polite"
    >
      Showing {{ visibleMovies.length }} of
      {{ filteredMovies.length }} movies
    </p>

    <div
      v-if="visibleMovies.length"
      class="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6"
    >
      <MovieCard
        v-for="(movie, index) in visibleMovies"
        :key="movie.id"
        :movie="movie"
        :priority="index < 2"
        @show-details="openDetails"
      />
    </div>

    <p
      v-else
      class="rounded-xl border border-[var(--color-border)] bg-[var(--color-panel)] p-6 text-[var(--color-muted)]"
    >
      No movies match those filters.
    </p>

    <button
      v-if="visibleMovies.length < filteredMovies.length"
      type="button"
      class="mt-8 rounded-xl bg-[var(--color-accent)] px-5 py-3 font-semibold text-[var(--color-page)] transition hover:brightness-110"
      @click="visibleCount += PAGE_SIZE"
    >
      Show more
    </button>

    <dialog
      ref="detailsDialog"
      class="m-auto w-[min(92vw,42rem)] rounded-2xl border border-[var(--color-border)] bg-[var(--color-panel)] p-0 text-[var(--color-text)] backdrop:bg-black/70"
      aria-labelledby="details-title"
      @click.self="closeDetails"
    >
      <div
        v-if="selectedMovie"
        class="grid sm:grid-cols-[minmax(0,0.8fr)_minmax(0,1.2fr)]"
      >
        <img
          :src="selectedMovie.poster"
          :alt="`${selectedMovie.name} poster`"
          class="max-h-80 w-full object-cover sm:h-full sm:max-h-none"
        />

        <div class="p-6">
          <div
            class="flex items-start justify-between gap-4"
          >
            <div>
              <h2
                id="details-title"
                class="text-2xl font-bold"
              >
                {{ selectedMovie.name }}
              </h2>

              <p
                class="mt-2 text-sm text-[var(--color-muted)]"
              >
                {{ selectedMovie.year }} ·
                {{ selectedMovie.genre.join() }} ·
                <span class="text-[var(--color-accent)]">
                  ★ {{ selectedMovie.rating }}
                </span>
              </p>
              <p
                class="mt-2 text-md text-[var(--color-muted)]"
              >
                {{ selectedMovie.quality }}
              </p>
              <a
                :href="selectedMovie.url"
                target="_blank"
                rel="noopener noreferrer"
                class="inline-flex my-1 font-medium items-center text-fg-brand hover:underline"
              >
                Go to Site
                <svg
                  class="w-4 h-4 ms-2 rtl:rotate-[270deg]"
                  aria-hidden="true"
                  xmlns="http://www.w3.org/2000/svg"
                  width="24"
                  height="24"
                  fill="none"
                  viewBox="0 0 24 24"
                >
                  <path
                    stroke="currentColor"
                    stroke-linecap="round"
                    stroke-linejoin="round"
                    stroke-width="2"
                    d="M18 14v4.833A1.166 1.166 0 0 1 16.833 20H5.167A1.167 1.167 0 0 1 4 18.833V7.167A1.166 1.166 0 0 1 5.167 6h4.618m4.447-2H20v5.768m-7.889 2.121 7.778-7.778"
                  />
                </svg>
              </a>
            </div>

            <button
              type="button"
              class="rounded-lg px-3 py-2 text-[var(--color-muted)] hover:bg-black/10 hover:text-[var(--color-text)]"
              aria-label="Close movie details"
              @click="closeDetails"
            >
              ✕
            </button>
          </div>

          <p
            class="mt-6 leading-relaxed text-[var(--color-muted)]"
          >
            {{ selectedMovie.description }}
          </p>
        </div>
      </div>
    </dialog>
  </section>
</template>
