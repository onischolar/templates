#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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
  let article=("original":"Original Article","review":"Review Article","letter":"Letter to the Editor","editorial":"Editorial","commentary":"Commentary","guideline":"Clinical Practice Guideline","consensus":"Consensus Statement","brief":"Brief Communication","technique":"How I do it").at(type-name,default:"Original Article")
  let named=not meta.is_blind and mode in ("complete","title","unblinded","main","cover-letter")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let families=g("family_names").split(regex(", *"))
  let names=authors.enumerate().map(((i,a))=>{
    let family=families.at(i,default:"")
    let n=a.name
    if family!="" and n.ends-with(family){[#n.slice(0,n.len()-family.len())#underline(family)]}else{n}
    if has(marks(a)){super(marks(a))}
    if a.at("corresponding",default:false){super("*")}
  })
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25.4mm,header:context {align(right)[#counter(page).display("1")]})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:8pt) if g("line_numbers",d:true) and mode in ("main","unblinded")
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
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
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
      if has(b){render-bib(b,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{manual}
    }
  }
  let title-sheet()={
    if has(meta.title) or authors.len()>0 or (named and ("author-contributions", "acknowledgements", "declaration", "funding", "ethics-statement").any(k=>has(s(k)))){
      block(width:100%,strong(article))
      if has(meta.title){block(width:100%,sticky:authors.len()>0,[#strong[Title:] #meta.title])}
      if authors.len()>0{
        block(width:100%,names.join([, ]))
        item("qualifications",[Qualifications:])
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        item("correspondence_address",[Address:])
      }
      item("running_title",[Running title:])
      item("body_word_count",[Main text word count:])
      item("abstract_word_count",[Abstract word count:])

      if named{
        for (k,label) in (("author-contributions","Author contributions"),("acknowledgements","Acknowledgements"),("declaration","Declaration"),("funding","Financial support"),("ethics-statement","Ethics approval")){
          if has(s(k)){part-label(label);s(k);parbreak()}
        }
      }
    }
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let d=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:d.body,title:d.title,translated:d.translated,note:d.note,footnotes:d.footnotes))<asian-art>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<asian-art>])
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let table-notes(body,note:none)={
    let notes=notes-of(body)
    {
      counter("annals-table-notes").update(0)
      show footnote:f=>{
        counter("annals-table-notes").step()
        context{[#super(numbering("a",counter("annals-table-notes").get().first()))#metadata(f.location())<annals-table-note-source>]}
      }
      body
    }
    if notes.len()>0 {counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;p.captions;table-notes(p.body,note:p.note);p.footnotes}else{oni-figure-layout(p)})
  let draw-art(item, legends:false)={
    let caption=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table and not legends {caption}
    if not legends {if item.kind==table {table-notes(item.body,note:item.note)} else {align(center,item.body)}}
    if item.kind==image {caption}
    if item.translated!=none {block(item.translated)}
    if item.kind!=table and item.note!=none {block(item.note)}
    item.footnotes
  }
  let separate-art(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<asian-art-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for value in ("body","figures","tables").map(s).filter(has) {value}
    }
    context for (i,item) in query(<asian-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw-art(item)
    }
  }
  show footnote.entry:e=>context if (mode not in ("figures","tables") or not query(<asian-art-note>).any(m=>m.value==e.note.location())) and not query(<annals-table-note-source>).any(m=>m.value==e.note.location()) {e}
  let record-art(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {oni-export-notice("is supplied separately; the legend follows the references.","另行提交；图题排在参考文献后。","另行提交；圖說排在參考文獻後。") } else {oni-export-notice("is supplied separately.","另行提交。","另行提交。")}]))
  }
  let body-art(kind)=context {
    let items=query(<asian-art>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 {
      pagebreak(weak:true)
      if kind==image {heading(numbering:none)[Figure legends]}
      for (i,item) in items.enumerate() {
        if kind==table and i>0 {pagebreak(weak:true)}
        draw-art(item,legends:kind==image)
      }
    }
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter]
    if has(meta.title){block(width:100%,strong(meta.title))}
    if has(s("cover-letter")){s("cover-letter");parbreak()}
  }
  if mode=="cover-letter"{cover()}
  if mode=="title"{title-sheet()}
  if mode in ("complete","main","unblinded"){
    let main-content=has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix"))
    let title-only-content=("author-contributions", "acknowledgements", "declaration", "funding", "ethics-statement").any(k=>has(s(k)))
    let print-title-sheet=mode=="complete" and named and (main-content or title-only-content) and (has(meta.title) or authors.len()>0 or title-only-content)
    if print-title-sheet {
      title-sheet()
      if main-content {pagebreak(weak:true)}
    }
    if has(meta.title) and (main-content or not print-title-sheet){block(width:100%,below:12pt,sticky:has(s("abstract")),strong(meta.title))}
    if mode in ("unblinded","main") and named{block(width:100%,names.join([, ]));for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}}
    if mode in ("unblinded","main") and named and title-only-content {
      part-label(oni-export-notice("Author declarations and acknowledgements belong on the title page.",
        "作者声明及致谢另交题名页。",
        "作者聲明及致謝另行提交題名頁。"))
    }
    let requires-abstract=type-name not in ("editorial","letter")
    if has(s("abstract")){
      if requires-abstract or mode=="complete"{
        heading(numbering:none)[Abstract]
        s("abstract");parbreak()
      }else{block(width:100%,[Abstract is not required for this article category; supplied in the complete review copy.])}
    }
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup().sorted()
    if terms.len()>0{
      if requires-abstract or mode=="complete"{block(width:100%,[#strong[Keywords:] #terms.join("; ")])}
      else{block(width:100%,[Keywords are not required for this article category; supplied in the complete review copy.])}
    }
    if has(g("new_knowledge")) or has(g("clinical_implications")){
      heading(numbering:none)[CLINICAL IMPACT]
      if has(g("new_knowledge")){block(width:100%,[ #strong[What is New] ]);g("new_knowledge");parbreak()}
      if has(g("clinical_implications")){block(width:100%,[ #strong[Clinical Implications] ]);g("clinical_implications");parbreak()}
    }
    if has(s("body")){
      show figure.where(kind:image).or(figure.where(kind:table)): f=>if mode!="complete" {record-art(f)} else {f}
      show table:t=>if mode!="complete" {pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<asian-art>#block(above:6pt,oni-export-notice("Unnumbered table is supplied separately.","未编号表格另行提交。","未編號表格另行提交。"))])} else {t}
      s("body");parbreak()
    }
    if named and mode=="complete"{section("competing-interests","Conflict of interest")}
    if named and mode in ("unblinded","main"){
      for (k,label) in (("author-contributions","Author contributions"),("competing-interests","Conflict of interest"),("declaration","Declaration"),("funding","Funding"),("ethics-statement","Ethics approval")){section(k,label)}
    }
    section(if named{"ai-disclosure"}else{"ai-disclosure-blind"},"AI disclosure")
    section("consent","Consent for publication")
    section("data-availability","Data availability")
    if has(s("appendix")){
      if mode=="complete"{appendix()}
      else{part-label([Appendix material is supplied separately.])}
    }
    if mode!="complete" and has(s("figures")) {
      show figure.where(kind:image):art-data
      s("figures")
    }
    bib()
    if has(s("tables")){
      if mode=="complete"{pagebreak(weak:true);section("tables","Tables")}
      else{part-label(oni-export-notice("Tables: Submit this separately.", "表格需另交。", "表格須另行提交。"))}
    }
    if mode!="complete" {body-art(image)}
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("figures")){
      if mode=="complete"{pagebreak(weak:true);section("figures","Figures")}
      else{part-label(oni-export-notice("Figures: Submit this separately.", "图件需另交。", "圖件須另行提交。"))}
    }
    if has(s("supporting-information")){
      if mode=="complete"{pagebreak(weak:true);section("supporting-information","Supplementary material")}
      else{part-label(oni-export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。"))}
    }
    if named and has(s("cover-letter")){
      if mode=="complete"{pagebreak(weak:true);cover()}
      else{part-label([The cover letter is supplied separately.])}
    }
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    section("supporting-information","Supplementary material")
    appendix()
    bib()
  }
  if mode=="figures"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    separate-art(image)
    section("figure-legends","Figure legends")
  }
  if mode=="tables"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    separate-art(table)
  }
}
