#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(if meta.is_blind and k in ("consent","data-availability") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind and mode in ("complete","main","title","cover")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:3pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:10pt,below:6pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  // Place table notes below the table body; ordinary text footnotes remain at the page foot.
  show footnote.entry: f=>context {
    if not query(<kspe-table-note>).any(item=>item.value.loc==f.note.location()) and not query(<visible-hidden-note>).any(item=>item.value==f.note.location()){f}
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      counter("kspe-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("kspe-table-note").step()
            context {
              let mark=numbering("a",counter("kspe-table-note").get().first())
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <kspe-table-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(6pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
        context {
          for item in query(selector(<kspe-table-note>).after(start).before(here())){
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
          }
        }
      }
    }else{
      alt-layout(parts)
    }
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:10pt,leading:3pt,entry-spacing:4pt,hanging-indent:18pt)}else{m}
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
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
      if has(g("equal_contribution")){block(width:100%,g("equal_contribution"))}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}}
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
  let source-art(content)={

    show figure.where(kind:image):f=>context {
      let p=oni-parts(f)
      if p!=none {pdf.artifact([#metadata(p.body)<visible-art>])}
    }
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(table).or(figure.where(kind:table)).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<visible-hidden-note>])}
    pdf.artifact(content)
  }
  let images-file()={
    set footnote.entry(separator:none)
    source-art(("introduction","methods","results","body","discussion","conclusion","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context {for (i,x) in query(<visible-art>).enumerate(){if i>0{pagebreak(weak:true)};align(center,x.value)}}
  }
  if mode=="title"{title()}
  if mode in ("complete","main"){
    title()
    section("abstract","Abstract")
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
    section("highlights","Highlights")
    if has(s("graphical-abstract")){
      if mode=="complete"{
        heading(numbering:none)[Graphical abstract]
        show figure: f=>f.body
        s("graphical-abstract")
        counter(figure.where(kind:image)).update(0)
        parbreak()
      }else{block(width:100%,oni-export-notice("Graphical abstract: Submit this separately. Select “Graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“独立图形摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「獨立圖形摘要」產生檔案。"))}
    }
    section("nomenclature","Nomenclature")
    s("body");parbreak()
    section("tables","Tables")
    section("figures","Figures")
    if mode=="main" and has(s("figures")){block(width:100%,[Upload the original artwork separately with its corresponding figure number.])}
    section("figure-legends","Figure legends")
    section("data-availability","Data availability")
    if named{
      section("author-contributions","Author contributions")
      section("funding","Funding")
      section("competing-interests","Conflicts of interest")
      section("ethics-statement","Ethics approval")
      section("declaration","Declaration")
    }
    section("consent","Consent")
    section("ai-declaration","Declaration of generative AI and AI-assisted technologies in the writing process")
    if named{section("acknowledgements","Acknowledgments")}
    bib()
    appendix()
    separate("supporting-information","Supplementary material","Supplementary material")
    if named and has(s("cover-letter")){if mode=="complete"{section("cover-letter","Cover letter")}else{block(width:100%,oni-export-notice("Cover letter: Submit this separately. Select “Cover letter” under Export file to create it.", "投稿信需另交。请在“导出文件”中选择“投稿信”生成文件。", "投稿信須另行提交。請在「匯出檔案」中選擇「投稿信」產生檔案。"))}}
  }
  if mode=="figures"{
    // Artwork preview only; the manuscript carries captions and references.
    set page(numbering:none)
    images-file()
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
  if mode=="cover"{
    if named{section("cover-letter","Cover letter");if has(s("cover-letter")){bib()}}
  }
  if mode=="graphical"{
    // The submission is an image file rather than a bibliographic document.
    set page(width:130mm,height:auto,margin:0pt,numbering:none)
    show figure: f=>f.body
    s("graphical-abstract")
  }
}
