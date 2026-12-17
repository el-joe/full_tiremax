"use client";
import useDir from "@/hooks/useDir";
import {
  createListCollection,
  Field,
  Portal,
  Select,
  Spinner,
} from "@chakra-ui/react";
import React, { useMemo } from "react";
import { useTranslations } from "next-intl";
import { Control, Controller, FieldValues, Path } from "react-hook-form";
import { groupBy } from "es-toolkit";

interface IProps<T extends FieldValues> extends Omit<
  Select.RootProps,
  "collection"
> {
  label?: string | React.ReactNode;
  placeholder: string;
  list: { label: string; value: string; group?: string }[];
  // onSelect?: (e: MenuSelectionDetails) => void;
  control?: Control<T>;
  name: Path<T>;
  err?: boolean;
  errMes?: string;
  triggerProps?: Select.TriggerProps;
  containerProps?: Field.RootProps;
  isLoading?: boolean;
  contentProps?: Select.ContentProps;
  grouped?: boolean;
}

function DropSelectList<T extends FieldValues>({
  list,
  placeholder,
  label,
  control,
  name,
  err,
  errMes,
  triggerProps,
  containerProps,
  isLoading,
  contentProps,
  grouped,
  ...rest
}: IProps<T>) {
  const tClear = useTranslations("common");
  // const collection = createListCollection({ items: list })
  const collection = useMemo(() => {
    return createListCollection({
      items: list ?? [],
      itemToString: (list) => list.label,
      itemToValue: (list) => list.value,
    });
  }, [list]);
  const categories = grouped
    ? Object.entries(groupBy(collection.items, (item) => item.group ?? ""))
    : [];
  const dir = useDir();
  return (
    <Field.Root {...containerProps} invalid={err}>
      {!!label && <Field.Label fontWeight={"semibold"}>{label}</Field.Label>}
      {!!control ? (
        <Controller
          control={control}
          name={name}
          render={({ field }) => (
            <Select.Root
              name={field.name}
              value={field.value}
              onValueChange={({ value }) => {
                field.onChange(value[0]);
              }}
              onInteractOutside={() => field.onBlur()}
              collection={collection}
              dir={dir}
            >
              <Select.HiddenSelect />
              <Select.Control>
                <Select.Trigger bg={"gray-4"} {...triggerProps}>
                  <Select.ValueText placeholder={placeholder} />
                </Select.Trigger>
                <Select.IndicatorGroup>
                  {isLoading && (
                    <Spinner size="xs" borderWidth="1.5px" color="fg.muted" />
                  )}
                  <Select.ClearTrigger cursor={"pointer"} aria-label={tClear("clear")} />
                  <Select.Indicator />
                </Select.IndicatorGroup>
              </Select.Control>
              <Portal>
                <Select.Positioner>
                  <Select.Content {...contentProps}>
                    {grouped
                      ? categories.map(([category, items]) => (
                          <Select.ItemGroup key={category} dir={dir}>
                            <Select.ItemGroupLabel dir={dir}>
                              {category}
                            </Select.ItemGroupLabel>
                            {items.map((item) => (
                              <Select.Item
                                item={item}
                                key={item.value}
                                dir={dir}
                              >
                                {item.label}
                                <Select.ItemIndicator />
                              </Select.Item>
                            ))}
                          </Select.ItemGroup>
                        ))
                      : collection.items.map((item) => (
                          <Select.Item item={item} key={item.value} dir={dir}>
                            {item.label}
                            <Select.ItemIndicator />
                          </Select.Item>
                        ))}
                  </Select.Content>
                </Select.Positioner>
              </Portal>
            </Select.Root>
          )}
        />
      ) : (
        <Select.Root dir={dir} {...rest} collection={collection}>
          <Select.HiddenSelect />
          <Select.Control>
            <Select.Trigger bg={"gray-4"} {...triggerProps}>
              <Select.ValueText placeholder={placeholder} />
            </Select.Trigger>
            <Select.IndicatorGroup>
              {isLoading && (
                <Spinner size="xs" borderWidth="1.5px" color="fg.muted" />
              )}
              <Select.ClearTrigger cursor={"pointer"} aria-label={tClear("clear")} />
              <Select.Indicator />
            </Select.IndicatorGroup>
          </Select.Control>
          <Portal>
            <Select.Positioner>
              <Select.Content {...contentProps}>
                {grouped
                  ? categories.map(([category, items]) => (
                      <Select.ItemGroup key={category} dir={dir}>
                        <Select.ItemGroupLabel dir={dir}>
                          {category}
                        </Select.ItemGroupLabel>
                        {items.map((item) => (
                          <Select.Item item={item} key={item.value} dir={dir}>
                            {item.label}
                            <Select.ItemIndicator />
                          </Select.Item>
                        ))}
                      </Select.ItemGroup>
                    ))
                  : collection.items.map((item) => (
                      <Select.Item item={item} key={item.value} dir={dir}>
                        {item.label}
                        <Select.ItemIndicator />
                      </Select.Item>
                    ))}
              </Select.Content>
            </Select.Positioner>
          </Portal>
        </Select.Root>
      )}
      <Field.ErrorText>{errMes}</Field.ErrorText>
    </Field.Root>
  );
}

export default DropSelectList;
