defmodule DashboardWeb.CoreComponents do
  @moduledoc """
  Provides core UI components.

  At first glance, this module may seem daunting, but its goal is to provide
  core building blocks for your application, such as tables, forms, and
  inputs. The components consist mostly of markup and are well-documented
  with doc strings and declarative assigns. You may customize and style
  them in any way you want, based on your application growth and needs.

  The foundation for styling is Tailwind CSS, a utility-first CSS framework,
  augmented with daisyUI, a Tailwind CSS plugin that provides UI components
  and themes. Here are useful references:

    * [daisyUI](https://daisyui.com/docs/intro/) - a good place to get
      started and see the available components.

    * [Tailwind CSS](https://tailwindcss.com) - the foundational framework
      we build on. You will use it for layout, sizing, flexbox, grid, and
      spacing.

    * [Phoenix.Component](https://hexdocs.pm/phoenix_live_view/Phoenix.Component.html) -
      the component system used by Phoenix. Some components, such as `<.link>`
      and `<.form>`, are defined there.

  """
  use Phoenix.Component
  use Gettext, backend: DashboardWeb.Gettext

  alias Phoenix.LiveView.JS

  ## JS Commands

  def show(js \\ %JS{}, selector) do
    JS.show(js,
      to: selector,
      time: 300,
      transition:
        {"transition-all ease-out duration-300",
         "opacity-0 translate-y-4 sm:translate-y-0 sm:scale-95",
         "opacity-100 translate-y-0 sm:scale-100"}
    )
  end

  def hide(js \\ %JS{}, selector) do
    JS.hide(js,
      to: selector,
      time: 200,
      transition:
        {"transition-all ease-in duration-200", "opacity-100 translate-y-0 sm:scale-100",
         "opacity-0 translate-y-4 sm:translate-y-0 sm:scale-95"}
    )
  end

  @doc """
  Translates an error message using gettext.
  """
  def translate_error({msg, opts}) do
    # When using gettext, we typically pass the strings we want
    # to translate as a static argument:
    #
    #     # Translate the number of files with plural rules
    #     dngettext("errors", "1 file", "%{count} files", count)
    #
    # However the error messages in our forms and APIs are generated
    # dynamically, so we need to translate them by calling Gettext
    # with our gettext backend as first argument. Translations are
    # available in the errors.po file (as we use the "errors" domain).
    if count = opts[:count] do
      Gettext.dngettext(DashboardWeb.Gettext, "errors", msg, msg, count, opts)
    else
      Gettext.dgettext(DashboardWeb.Gettext, "errors", msg, opts)
    end
  end

  @doc """
  Translates the errors for a field from a keyword list of errors.
  """
  def translate_errors(errors, field) when is_list(errors) do
    for {^field, {msg, opts}} <- errors, do: translate_error({msg, opts})
  end

  ## CUSTOM COMPONENTS (WIP)

  @doc """
  Alphabetical pinned rows table (DaisyUI v5).

  ## Props
    * `:groups` – map `%{"A" => ["Ant-Man", ...]}` ou liste `[{"A", [...]}, ...]`
    * `:height` – classe Tailwind de hauteur du conteneur (ex: "max-h-96") – défaut "max-h-96"
    * `:class` – classes supplémentaires pour `<table>`
    * `:row_class` – classes pour `<td>`
    * `:zebra` – active `table-zebra` si `true`

  ## Slots
    * `:row` – contenu custom de la ligne. Reçoit `:item`.

  """
  attr :groups, :any, required: true
  attr :height, :string, default: "max-h-96"
  attr :class, :string, default: nil
  attr :row_class, :string, default: nil
  attr :zebra, :boolean, default: false

  slot :row, doc: "Custom row. Gets :item" do
    attr :item, :any
  end

  def table_pin_rows(assigns) do
    groups = normalize_groups(assigns.groups)
    assigns = assign(assigns, groups: groups)

    ~H"""
    <div class={["overflow-y-auto", @height]}>
      <table class={["table table-pin-rows", @zebra && "table-zebra", @class || "bg-base-100"]}>
        <!-- thead optionnel si tu veux des colonnes nommées -->
        <!-- <thead><tr><th>Label</th></tr></thead> -->

        <tbody :for={{section, items} <- @groups} id={"grp-#{section}"}>
          <!-- Row "pinnée" pour la section -->
          <tr>
            <th class="sticky top-0 z-[1] bg-base-200/90 backdrop-blur supports-[backdrop-filter]:bg-base-200/70 text-base-content/70 font-semibold tracking-wide">
              {section}
            </th>
          </tr>

          <%= for item <- items do %>
            <tr>
              <td class={@row_class}>
                <%= if @row != [] do %>
                  {render_slot(@row, item: item)}
                <% else %>
                  {item}
                <% end %>
              </td>
            </tr>
          <% end %>
        </tbody>
      </table>
    </div>
    """
  end

  ## Helpers

  defp normalize_groups(groups) when is_map(groups) do
    groups
    |> Enum.sort_by(fn {k, _} -> k end, :asc)
  end

  defp normalize_groups(groups) when is_list(groups) do
    cond do
      Enum.all?(groups, &match?({_k, _v}, &1)) ->
        groups

      Enum.all?(groups, &match?(%{section: _, items: _}, &1)) ->
        Enum.map(groups, &{&1.section, &1.items})

      true ->
        raise ArgumentError,
              "table_pin_rows :groups must be a map or a list of {section, items} or %{section, items}"
    end
  end
end
