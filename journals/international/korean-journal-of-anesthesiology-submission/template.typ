#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode = g("document_part",d:"complete")
  let type-name=g("article_type",d:"original")
  let article=("original": "Original Article", "review": "Review Article", "case": "Case Report", "letter": "Letter to the Editor", "meta-analysis": "Meta-analysis", "experimental": "Experimental Research").at(type-name,default:"Original Article")
  let named = not meta.is_blind and mode in ("complete", "title", "main",)
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}])
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:8pt) if g("line_numbers",d:false) and mode=="complete"
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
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
    if has(meta.title) or authors.len()>0{
      block(width:100%,strong(article))
      if has(meta.title){block(width:100%,sticky:authors.len()>0,[#strong[Title:] #meta.title])}
      if authors.len()>0{
        block(width:100%,names.join([, ]))
        if has(g("qualifications")){item("qualifications",[Qualifications:])}
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        if contacts.len()>0{
          for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        }
        item("correspondence_address",[Address:])
        item("correspondence_phone",[Telephone:])
      }
      item("running_title",[Running title:])
      if named{item("prior_presentations",[Prior presentations:]);item("irb_number",[IRB number:]);item("research_registration",[Research registration number:])}
      if named{
        for (k,label) in (("author-contributions","Author contributions"),("competing-interests","Conflicts of interest"),("acknowledgements","Acknowledgements"),("declaration","Declaration"),("funding","Funding/support"),("ethics-statement","Ethics approval"),("consent","Patient consent")){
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
  let draw-art(item, legends:false)={
    let caption=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table and not legends {caption}
    if not legends {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image {caption}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  let separate-art(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<asian-art-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for value in ("body","appendix","figures","tables").map(s).filter(has) {value}
    }
    context for (i,item) in query(<asian-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw-art(item)
    }
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<asian-art-note>).any(m=>m.value==e.note.location()) {e}
  let record-art(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {oni-export-notice("is included automatically in Export file → Separate figures; the legend follows the references.","已自动纳入“导出文件 → 独立图件”；图题排在参考文献后。","已自動納入「匯出檔案 → 獨立圖件」；圖說排在參考文獻後。") } else {oni-export-notice("follows the references in this manuscript.","已自动排在本文参考文献之后。","已自動排在本文參考文獻之後。")}]))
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
  if mode=="title"{title-sheet()}
  if mode in ("complete","main"){
    if mode=="complete" and named and (has(meta.title) or authors.len()>0){title-sheet();pagebreak(weak:true)}
    if named and mode=="main"{title-sheet()}else if has(meta.title){block(width:100%,below:12pt,sticky:has(s("abstract")),strong(meta.title))}
    item("running_title",[Running title:])
    let requires-abstract=type-name not in ("letter",)
    if has(s("abstract")){
      if requires-abstract or mode=="complete"{
        heading(numbering:none)[Abstract]
        s("abstract");parbreak()
      }else{block(width:100%,[An abstract is not required for this manuscript category. Review the complete copy or move relevant text to the main text.])}
    }
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
    if terms.len()>0{block(width:100%,[#strong[Key words:] #(terms.join("; ")).])}
    show heading.where(level:1):it=>{pagebreak(weak:true);it}
    if has(s("body")){
      show figure.where(kind:image).or(figure.where(kind:table)): f=>if mode!="complete" {record-art(f)} else {f}
      show table:t=>if mode!="complete" {pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<asian-art>#block(above:6pt,oni-export-notice("Unnumbered table follows the references.","未编号表格已自动排在参考文献之后。","未編號表格已自動排在參考文獻之後。"))])} else {t}
      s("body");parbreak()
    }
    if has(s("data-availability")){section("data-availability","Data availability")}
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="main" {record-art(f)} else {f}
      show table:t=>if mode=="main" {pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<asian-art>#block(above:6pt)[Unnumbered table follows the references.]])} else {t}
      appendix()
    }
    if mode!="complete" and has(s("figures")) {
      show figure.where(kind:image):art-data
      s("figures")
    }
    bib()
    if mode!="complete" {body-art(table)}
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):f=>{pagebreak(weak:true);f}
      section("tables","Tables")
    }
    if mode!="complete" {body-art(image)}
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("figures")){
      if mode=="complete"{pagebreak(weak:true);section("figures","Figures")}
      else{part-label(oni-export-notice("Figures: Submit this separately. Select “Separate figures” under Export file to create it.", "图件需另交。请在“导出文件”中选择“独立图件”生成文件。", "圖件須另行提交。請在「匯出檔案」中選擇「獨立圖件」產生檔案。"))}
    }
    if has(s("supporting-information")){
      if mode=="complete"{pagebreak(weak:true);section("supporting-information","Supplementary material")}
      else{part-label(oni-export-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    section("supporting-information","Supplementary material")
    bib()
  }
  if mode=="figures"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    separate-art(image)
  }
}
