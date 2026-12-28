#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots={
    let out=slots
    for (k,safe) in (("consent","consent-blind"), ("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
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
  set footnote.entry(separator:none) if mode=="figures"
  let named=not meta.is_blind and mode in ("complete","main","title")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:12pt,spacing:12pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:16pt,below:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  // Place table notes below the table body; ordinary text footnotes remain at the page foot.
  show footnote.entry: f=>context {
    if not query(<jae-table-note>).any(item=>item.value.loc==f.note.location()){f}
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(8pt,weak:true)}
      counter("jae-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("jae-table-note").step()
            context {
              let mark=numbering("a",counter("jae-table-note").get().first())
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <jae-table-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(8pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
        context {
          for item in query(selector(<jae-table-note>).after(start).before(here())){
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
          }
        }
      }
    }else{oni-figure-layout(parts)}
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:18pt)}else{m}
    }
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    a;parbreak()
  }
  let title()={
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:18pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
    }
  }
  let separate(k,label,option)=if has(s(k)){
    if mode=="complete"{section(k,label)}
    else{block(width:100%,oni-export-notice(
      [#label is supplied separately. Select “#option” under Export file to create it.],
      if k=="highlights" {[研究亮点需另交。请在“导出文件”选择“独立研究亮点”。]}else{[补充材料需另交。请在“导出文件”选择“独立补充材料”。]},
      if k=="highlights" {[研究亮點須另交。請在「匯出檔案」選擇「獨立研究亮點」。]}else{[補充材料須另交。請在「匯出檔案」選擇「獨立補充材料」。]}
    ))}
  }
  let art-record(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let body=if p==none{f.body}else{p.body}
    let label=if n==none{none}else{[#f.supplement #n]}
    let translated=if p==none{none}else{p.translated}
    let note=if p==none{none}else{p.note}
    let footnotes=if p==none{none}else{p.footnotes}
    pdf.artifact([#metadata((kind:f.kind,body:body,label:label,title:cap,translated:translated,note:note,footnotes:footnotes))<art-file>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,body:t,label:none,title:none,translated:none,note:none,footnotes:none))<art-file>])
  let art-source(content,both:false)={
    show figure:f=>if f.kind==image or (both and f.kind==table){art-record(f)}
    show table:t=>if both{raw-record(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let art-replay()=context {
    for (i,p) in query(<art-file>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let caption=block(width:100%,sticky:p.kind==table,{
        set par(first-line-indent:0pt)
        if p.label!=none{[#p.label. ]}
        if p.title!=none{p.title}
        if p.translated!=none{parbreak();p.translated}
      })
      if p.kind==table{
        caption
        p.body
      }else{
        align(center,p.body)
        caption
      }
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  }
  if mode=="title"{title()}
  if mode in ("complete","main"){
    title()
    section("abstract","Abstract")
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
    if has(g("jel_codes")){block(width:100%,[#strong[JEL classification:] #g("jel_codes")])}
    s("body");parbreak()
    section("tables","Tables")
    section("figures","Figures")
    if mode=="main" and has(s("figures")){block(width:100%,oni-export-notice("Select “Separate figures” under Export file or upload the original image separately.", "请在“导出文件”中选择“独立图件”，或另行上传原图。", "請在「匯出檔案」中選擇「獨立圖件」，或另行上傳原圖。"))}
    section("figure-legends","Figure legends")
    if named{
      section("author-contributions","CRediT authorship contribution statement")
      section("funding","Funding")
      section("competing-interests","Declaration of competing interests")
      section("ethics-statement","Ethics statement")
      section("declaration","Declaration")
    }
    section("consent","Consent")
    section("data-availability","Data availability")
    section("ai-declaration","Declaration of generative AI and AI-assisted technologies in the writing process")
    if named{section("acknowledgements","Acknowledgments")}
    bib()
    appendix()
    separate("highlights","Highlights","Highlights")
    if has(s("graphical-abstract")){
      if mode=="complete"{
        heading(numbering:none)[Graphical abstract]
        show figure: f=>f.body
        s("graphical-abstract")
      }else{block(width:100%,oni-export-notice("Graphical abstract: Submit this separately. Select “Graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“独立图形摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「獨立圖形摘要」產生檔案。"))}
    }
    separate("supporting-information","Supplementary material","Supplementary material")
  }
  if mode=="figures"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    set footnote.entry(separator:none)
    art-source({s("body");s("tables");s("figures");appendix()})
    art-replay()
    section("figure-legends","Figure legends")
    bib()
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
  if mode=="highlights"{
    section("highlights","Highlights")
    if has(s("highlights")){bib()}
  }
  if mode=="graphical"{
    // The submission is an image file rather than a bibliographic document.
    set page(width:130mm,height:auto,margin:0pt,numbering:none)
    show figure: f=>f.body
    s("graphical-abstract")
  }
}
