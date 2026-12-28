#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let type-name=g("article_type",d:"original")
  let article=("original":"Original Article","review":"Invited Review","letter":"Letter to the Editor","short":"Short Communication","epidemiology":"Epidemiology Communication","invited":"Invited Article","case":"Case Report","brief":"Brief Communication","perspective":"Perspective","correspondence":"Correspondence").at(type-name,default:"Original Article")
  let named=not meta.is_blind and mode in ("complete","main","title")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}])
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  show: oni-figures
  set page(paper:"a4",margin:25mm,header:context {align(right)[#counter(page).display("1")]})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading: 15.6pt,spacing: 15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:8pt) if g("line_numbers",d:true) and mode=="main"
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show list:set par.line(numbering:none)
  show enum:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading: 15.6pt,spacing: 15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading: 15.6pt,spacing: 15.6pt)
  show table.cell: it=>{
    set text(weight:"regular",style:"normal")
    show strong: it=>it.body
    show emph: it=>it.body
    it
  }
  set math.equation(numbering:"(1)")
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let item(k,label,fs:12pt)=if has(g(k)){block(width:100%,text(size:fs,[#strong(label) #g(k)]))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let part-label(label)=block(width:100%,sticky:true,above:6pt,below:6pt,strong(label))
  let appendix()={
    if has(s("appendix")){
      let c=s("appendix")
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      c;parbreak()
    }
  }
  let bib()={
    let b=s("bibliography")
    let manual=s("bib_manual")
    if has(b) or has(manual){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:12pt,leading: 15.6pt,entry-spacing: 15.6pt,hanging-indent:18pt)}else{manual}
    }
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  let title-sheet()={
    if has(meta.title) or authors.len()>0{
      block(width:100%,strong(article))
      if has(meta.title){block(width:100%,sticky:authors.len()>0,strong(meta.title))}
      item("running_title",[Running title:])
      if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
      if authors.len()>0{
        block(width:100%,names.join([, ]))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        item("correspondence_address",[Address:])
        item("correspondence_phone",[Telephone:])
      }

    }
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only {f};return}
      let p=oni-parts(f)
      if p==none {if not only {f};return}
      let num=if f.numbering!=none {numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only {
        [[#f.supplement#if num!=none { [ #num] }] #if f.kind==table {[is submitted separately. Select Export file → Separate tables.]}else{[is submitted separately. Select Export file → Separate figures.]}]
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,num:none,supplement:[Table]))<submission-art>#if not only {[Unnumbered table is submitted separately. Select Export file → Separate tables.]}])
    if only {
      show text:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      body
    }else{body}
  }
  let replay-art(kind,legends:false)=context {
    for (n,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if not legends and (mode=="main" or n>0) {pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends {caption} else if kind==table {caption;item.body} else {align(center,item.body);caption}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
    }
  }
  show footnote.entry: entry=>context {if mode not in ("figures","tables") or not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
  if mode=="title"{title-sheet()}
  if mode in ("complete","main"){
    title-sheet()
    let main-content=has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix"))
    if main-content and (has(meta.title) or authors.len()>0){pagebreak(weak:true)}
    let requires-abstract=type-name not in ("letter")
    if has(s("abstract")){
      if requires-abstract or mode=="complete"{section("abstract","Abstract")}
      else{part-label([An abstract is not required for this category. Review the complete copy or move relevant text into the manuscript.])}
    }

    if has(s("body")){
      if mode=="main" {capture-art(s("body"))} else {s("body")}
      parbreak()
    }
    if named{
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgments]
        if has(s("acknowledgements")){s("acknowledgements");parbreak()}
        if has(s("funding")){s("funding");parbreak()}
      }
      section("competing-interests","Conflict of interest")
      section("author-contributions","Author contributions")
      section("declaration","Declaration")
      section("ethics-statement","Ethics approval")
    }
    section("consent","Consent for publication")
    section("data-availability","Data availability")
    section("ai-declaration","Declaration of generative AI and AI-assisted technologies in the manuscript preparation process")
    if has(s("appendix")){
      if mode=="complete"{appendix()}
      else{part-label([JJID does not accept supplemental material. Incorporate necessary appendix content into the manuscript or its tables and figures.])}
    }
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supporting material (review copy only)")}
      else{part-label([JJID does not accept supplemental material. Incorporate relevant content into the manuscript, tables or figures.])}
    }
    bib()
    if mode=="main" {
      context {
        if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
          pagebreak(weak:true)
          heading(numbering:none)[Figure legends]
          replay-art(image,legends:true)
          if has(s("figure-legends")) {s("figure-legends");parbreak()}
        }
      }
    } else if has(s("figure-legends")) {pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("tables")){
      if mode=="complete"{pagebreak(weak:true);section("tables","Tables")}
      else{part-label(oni-export-notice("Tables: Submit this separately. Select “Separate tables” under Export file to create it.", "表格需另交。请在“导出文件”中选择“独立表件”生成文件。", "表格須另行提交。請在「匯出檔案」中選擇「獨立表件」產生檔案。"))}
    }
    if has(s("figures")){
      if mode=="complete"{pagebreak(weak:true);section("figures","Figures")}
      else{part-label(oni-export-notice("Figures: Submit this separately. Select “Separate figures” under Export file to create it.", "图件需另交。请在“导出文件”中选择“独立图件”生成文件。", "圖件須另行提交。請在「匯出檔案」中選擇「獨立圖件」產生檔案。"))}
    }
  }
  if mode=="figures"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    capture-art(s("body"),only:true)
    replay-art(image)
    section("figures","Figures")
    section("figure-legends","Figure legends")
  }
  if mode=="tables"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    capture-art(s("body"),only:true)
    replay-art(table)
    section("tables","Tables")
  }
}
