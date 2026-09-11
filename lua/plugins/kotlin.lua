return {
  {
    'AlexandrosAlexiou/kotlin.nvim',
    ft = 'kotlin',
    dependencies = {
      'mason-org/mason.nvim',
      'mason-org/mason-lspconfig.nvim',
      'folke/trouble.nvim',
    },
    opts = {
      root_markers = { 'gradlew', 'settings.gradle.kts', 'settings.gradle', '.git' },
    },
  },
}
