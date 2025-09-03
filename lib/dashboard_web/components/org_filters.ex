defmodule GatewayWeb.OrgFilters do
  use Phoenix.Component

  # Props
  attr :filters, :map, default: %{}
  attr :class, :string, default: nil

  def org_filters(assigns) do
    ~H"""
    <div class={["space-y-2", @class]}>
      <.form for={%{}} as={:filters} phx-change="filters_change" phx-submit="filters_apply">
        <div class="flex flex-wrap items-center gap-2">
          <!-- email_domain -->
          <label class="input input-bordered flex items-center gap-2 w-72">
            <span class="opacity-60">@</span>
            <input type="text" name="email_domain" value={@filters["email_domain"] || ""} placeholder="email domain (ex: acme.com)" class="grow" phx-debounce="300" />
          </label>

          <!-- Env -->
          <select name="env" class="select select-bordered w-48">
            <option value="">Environments : All</option>
            <option value="sandbox" selected={@filters["env"] == "sandbox"}>Sandbox</option>
            <option value="production" selected={@filters["env"] == "production"}>Production</option>
          </select>

          <!-- Date de création -->
          <label class="input input-bordered">
            <input type="date" name="created_from" value={@filters["created_from"] || ""} />
          </label>
          <span class="opacity-60">→</span>
          <label class="input input-bordered">
            <input type="date" name="created_to" value={@filters["created_to"] || ""} />
          </label>

          <!-- Connexions -->
          <div class="dropdown">
            <div tabindex="0" class="btn">Connections</div>
            <ul tabindex="0" class="dropdown-content menu p-2 shadow bg-base-100 rounded-box w-64">
              <li>
                <label class="label cursor-pointer justify-start gap-2">
                  <input type="checkbox" class="checkbox checkbox-sm" name="password_connection" value="1"
                         checked={truthy?(@filters["password_connection"])} />
                  <span>PasswordConnection</span>
                </label>
              </li>
              <li>
                <label class="label cursor-pointer justify-start gap-2">
                  <input type="checkbox" class="checkbox checkbox-sm" name="magic_link_connection" value="1"
                         checked={truthy?(@filters["magic_link_connection"])} />
                  <span>MagicLinkConnection</span>
                </label>
              </li>
              <li>
                <label class="label cursor-pointer justify-start gap-2">
                  <input type="checkbox" class="checkbox checkbox-sm" name="sso_connection" value="1"
                         checked={truthy?(@filters["sso_connection"])} />
                  <span>SsoConnection</span>
                </label>
              </li>
              <li>
                <label class="label cursor-pointer justify-start gap-2">
                  <input type="checkbox" class="checkbox checkbox-sm" name="directory_sync" value="1"
                         checked={truthy?(@filters["directory_sync"])} />
                  <span>DirectorySync</span>
                </label>
              </li>
            </ul>
          </div>

          <!-- Actions -->
          <div class="join ml-auto">
            <button type="button" class="btn btn-outline btn-sm join-item" phx-click="filters_reset">Réinitialiser</button>
            <button class="btn btn-primary btn-sm join-item" type="submit">Appliquer</button>
          </div>
        </div>
      </.form>

      <!-- Filtres actifs -->
      <%= if active_chips?(@filters) do %>
        <div class="flex flex-wrap gap-2">
          <%= for {k, v} <- chips(@filters) do %>
            <div class="badge badge-outline gap-1">
              <%= v %>
              <button class="btn btn-ghost btn-xs px-1"
                phx-click="filters_remove"
                phx-value-key={k}
                aria-label={"Retirer #{v}"}>✕</button>
            </div>
          <% end %>
        </div>
      <% end %>
    </div>
    """
  end

  # ==== helpers rendu ====

  defp truthy?(v), do: v in ["1", "true", true, "on"]

  defp active_chips?(filters), do: chips(filters) != []

  defp chips(f) do
    []
    |> maybe_add("email_domain", f["email_domain"], fn v -> "Domaine: #{v}" end)
    |> maybe_add("env", f["env"], fn v -> "Env: #{String.capitalize(v)}" end)
    |> maybe_add("created_from", f["created_from"], fn v -> "Depuis #{v}" end)
    |> maybe_add("created_to", f["created_to"], fn v -> "Jusqu’au #{v}" end)
    |> maybe_add("password_connection", truthy?(f["password_connection"]), fn _ -> "Password" end)
    |> maybe_add("magic_link_connection", truthy?(f["magic_link_connection"]), fn _ -> "Magic Link" end)
    |> maybe_add("sso_connection", truthy?(f["sso_connection"]), fn _ -> "SSO" end)
    |> maybe_add("directory_sync", truthy?(f["directory_sync"]), fn _ -> "Directory Sync" end)
  end

  defp maybe_add(acc, _k, v, _fmt) when v in [nil, "", false], do: acc
  defp maybe_add(acc, k, v, fmt) when is_function(fmt, 1), do: acc ++ [{k, fmt.(v)}]
end
