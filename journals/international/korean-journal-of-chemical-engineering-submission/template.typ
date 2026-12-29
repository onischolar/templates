#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(if meta.is_blind and k in ("competing-interests","data-availability") {k+"-blind"} else {k}, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "complete")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en",default:"")) { u.name_en } else { u.name }).filter(has).dedup()
  let all-units = authors.map(aff).flatten().dedup()
  set document(title: if has(meta.title) { meta.title } else { none }, author: authors.map(a => a.name))
  let running = g("running_title")
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  let editor-letter=g("article_type")=="Letter to the Editor"
  let review-lead=if editor-letter{15.6pt}else{12pt}
  set par(first-line-indent: 0pt, leading: review-lead, spacing: review-lead, justify: false)
  set heading(numbering: none)
  show heading: h => block(width: 100%, sticky: true, above: 14pt, below: 5pt,
    text(size: if h.depth == 1 {12pt} else {11pt}, weight: if h.depth <= 2 {"bold"} else {"regular"}, style: if h.depth >= 3 {"italic"} else {"normal"}, h.body))
  set figure(gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind:image): set figure(supplement: [Fig.])
  show figure.where(kind:table): set figure(supplement: [Table])
  show figure.where(kind:table): set figure.caption(position: top)
  show figure.where(kind:image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position:top): set block(sticky:true)
  show figure: set block(above: 8pt, below: 8pt)
  set table(inset: (x:4pt,y:4pt), align: left+top)
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 3pt,spacing:3pt)
  let part(k, title) = {
    if has(s(k)) {
      let c=s(k)
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {heading(numbering:none,title)}
      c
      parbreak()
    }
  }
  let bib() = {
    let manual=s("bib_manual")
    let automatic=s("bibliography")
    if has(manual) or has(automatic) {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if has(automatic) {render-bib(automatic,size:11pt,leading:if editor-letter{14.3pt}else{11pt},entry-spacing:if editor-letter{14.3pt}else{11pt},hanging-indent:16pt)}
      else {manual}
    }
  }
  let title-page() = {
    if has(g("article_type")) {text(size:11pt,g("article_type"));parbreak()}
    if has(meta.title) {block(width:100%,below:12pt,sticky:authors.len()>0,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if authors.len()>0 {
      let lines=authors.map(a=>{
        let marks=aff(a).map(u=>str(all-units.position(x=>x==u)+1)).join(",")
        [#a.name#if has(marks){super(marks)}#if a.at("corresponding",default:false){super("*")}]
      })
      align(center,lines.join(", ",last:" and "));parbreak()
      for (i,u) in all-units.enumerate() {align(center,[#super(str(i+1)) #u]);parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{let candidates=authors.filter(a=>has(a.at("email",default:"")));if candidates.len()>0{contacts=(candidates.first(),)}}
      for a in contacts {
        [*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()
      }
      if has(g("correspondence")) {g("correspondence");parbreak()}
    }
    if has(running) {[*Running title:* #running];parbreak()}
  }
  let abstract() = {
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
    if terms.len()>0 {block(above:6pt,[*Keywords:* #terms.join(", ")])}
  }
  let supplement() = {
    if has(s("appendix")){part("appendix","Appendix")}
    part("supporting-information","Supporting information")
  }
  let capture-independent(source)={
      show figure: f => context {
        if f.kind in (image,table) {
          let p=oni-parts(f)
          if p!=none {
            pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,
              separator:if f.caption==none{[. ]}else{f.caption.at("separator",default:[. ])}))<independent-object>])
          }
        }
      }
      show table:t=>pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,separator:[]))<independent-object>])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<independent-note>])}
      show selector(list).or(enum).or(parbreak):none
      pdf.artifact(source)
  }
  let separate(kind, legends:false, each-page:false) = {
    capture-independent({for k in ("abstract","introduction","experimental-section","body","results","discussion","conclusion","tables","figures"){if has(s(k)){s(k)}}})
    context {
      let shown=false
      for p in query(<independent-object>).map(x=>x.value).filter(p=>p.kind==kind) {
        let cap=if p.number!=none or p.title!=none {[#p.number#if p.number!=none and p.title!=none{p.separator}#p.title]}else{none}
        if each-page and shown {pagebreak(weak:true)}
        shown=true
        if legends {
          if cap!=none{block(width:100%,above:8pt,below:8pt,cap)}
        }else if p.kind==table {
          if cap!=none{block(width:100%,sticky:true,above:8pt,below:5pt,cap)}
          p.body
        }else{figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)}
        if p.translated!=none{parbreak();p.translated}
        if p.note!=none{parbreak();p.note}
      }
    }
  }
  if mode == "cover" {
    if named and has(s("cover-letter")){title-page();part("cover-letter","Cover letter")}
  } else if mode == "supplement" {
    if has(meta.title){heading(numbering:none,meta.title)}
    supplement()
    bib()
  } else if mode == "figures" {
    heading(numbering:none)[Figures]
    separate(image)
    part("figure-legends","Figure legends")
  } else if mode == "tables" {
    heading(numbering:none)[Tables]
    separate(table)
  } else {
    if mode=="complete" and named and has(s("cover-letter")) {title-page();part("cover-letter","Cover letter");pagebreak(weak:true)}
    title-page()
    if (has(s("abstract")) or meta.keywords_list.len()>0) {pagebreak(weak:true)}
    abstract()
    if (has(s("body")) or has(s("introduction")) or has(s("experimental-section")) or has(s("results"))) {pagebreak(weak:true)}
    part("introduction","Introduction")
    part("experimental-section","Experimental section")
    if has(s("body")) {s("body");parbreak()}
    part("results","Results")
    part("discussion","Discussion")
    part("conclusion","Conclusion")
    if named {part("acknowledgements","Acknowledgments");part("funding","Funding")}
    part("competing-interests","Conflict of interest")
    part("data-availability","Data availability")
    part("nomenclature","Nomenclature")
    if mode=="main" and has(s("tables")){capture-independent(s("tables"))}
    bib()
    if mode=="main" {
      if has(s("appendix")) {block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Appendix: Submit this separately. Select “Supporting information” under Export file to create it.", "附录需另交。请在“导出文件”中选择“补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))}
      if has(s("supporting-information")) {block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Supporting information: Submit this separately. Select “Supporting information” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))}
      if has(s("tables")) {block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Tables: Submit this separately. Select “Tables file” under Export file to create it.", "表格需另交。请在“导出文件”中选择“独立表格”生成文件。", "表格須另行提交。請在「匯出檔案」中選擇「獨立表格」產生檔案。")))}
      if has(s("figures")) {block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Figures: Submit this separately. Select “Figures file” under Export file to create it.", "图件需另交。请在“导出文件”中选择“独立图件”生成文件。", "圖件須另行提交。請在「匯出檔案」中選擇「獨立圖件」產生檔案。")))}
      if has(s("figure-legends")) {block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Figure legends: Submit this separately. Select “Figures file” under Export file to create it.", "图注需另交。请在“导出文件”中选择“独立图件”生成文件。", "圖說須另行提交。請在「匯出檔案」中選擇「獨立圖件」產生檔案。")))}
    }
    if mode=="complete" {
      {
        for (key,title) in (("tables","Tables"),("figures","Figures"),("figure-legends","Figure legends")) {
          if has(s(key)) {pagebreak(weak:true);part(key,title)}
        }
      }
      if has(s("appendix")) or has(s("supporting-information")) {pagebreak(weak:true);supplement()}
    }
  }
}
