#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics") {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default:"review-copy")
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k,title) = {
    if has(k) {
      let content=slot(k)
      let cs=content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k,title) = {
    let v=get(k)
    if v not in ("",none,[]) { [#strong(title) #v]; parbreak() }
  }
  set document(title:if meta.title=="" {"Untitled manuscript"} else {meta.title}, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align: bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:24.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  show heading.where(level:1): it => block(width:100%,sticky:true,align(center,upper(it.body)))
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18.6pt,below:18.6pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(clearance:14pt,gap:5pt)
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("supporting-information","Supporting information")
    part("appendix","Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    part("figures","Figures")
  } else if mode == "tables-file" {
    part("tables","Tables")
  } else {
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))
  }
  if authors.len()>0 {
    {
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:8pt,{
        for (i,a) in authors.enumerate() {
          if i>0 { if i==authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0 {super(marks.join(","))}
        }
      })
      for (i,u) in all-units.enumerate() {
        [#super(str(i+1)) #u];parbreak()
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {
        let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none))
        contacts=if eligible.len()>0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email=a.at("email",default:"")
        if email not in ("",none) {[, #link("mailto:"+email,email)]}
        parbreak()
      }
      field("short_title","Running title:")
      field("correspondence_address","Correspondence address:")
      field("correspondence_phone","Correspondence phone:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if not is-title {
  part("interpretive-summary", "Interpretive summary")
  part("highlights", "Highlights")
  if has("abstract") {
    heading(numbering:none)[Abstract]
    if has("abstract") {slot("abstract");parbreak()}
  }
  if meta.keywords_list.len()>0 {[#strong("Keywords:") #meta.keywords_list.join(", ")];parbreak()}

  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    slot("body")
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  part("supplement-list","Supporting information")
  if has("notes") or has("acknowledgements") or has("funding") or has("ethics") or has("competing-interests") or has("ai-disclosure") or has("data-availability") {
    heading(numbering:none)[Notes]
    if has("notes") {slot("notes");parbreak()}
    for (k,title) in (("acknowledgements","Acknowledgments"),("funding","Funding"),("ethics","Ethics"),("competing-interests","Conflicts of interest"),("ai-disclosure","AI disclosure"),("data-availability","Data availability")) {
      if has(k) and (named or k in ("ethics","data-availability")) { [#strong(title+":") #slot(k)];parbreak() }
    }
  }
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
  }

  part("tables", "Tables")
  part("figures", "Figures")
  part("figure-legends", "Figure legends")
  if has("appendix") and not is-main {part("appendix","Appendix")} else if mode == "manuscript" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supporting material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))
    }
  }
  if not is-main {part("supporting-information","Supporting information")} else if mode == "manuscript" {
    if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information: Submit this separately. Select “Separate supporting material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))
    }
  }
  }
  }
}
