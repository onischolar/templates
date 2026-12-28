#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let local-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"anonymous-complete")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","data-sheet","manuscript","anonymous-complete")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(size:12pt,weight:"bold")
  show heading.where(level:3): set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6): set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) {block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  }
  let section(t,k) = {
    if available(k) {heading(numbering:none,t);s(k);parbreak()}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let abstract() = {section("Abstract","abstract");keywords()}
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for field in (units.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) {block(field)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    if has(g("short_title")) {block([Short title: #g("short_title")])}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Declaration of competing interest","conflicts")
    section("Author contributions","author-contributions")
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("Author biographies","biography")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else {s("bib_manual")}
    }
  }
  let flow(x) = {if has(x){x}}
  let appendices() = context {
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
  }

  let mark(it) = context {
    let n=counter(figure.where(kind:it.kind)).at(it.location()).first()
    block(width:100%,above:12pt,below:12pt,align(center,[Insert #it.supplement #numbering(it.numbering,n) here]))
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {first-title(t:[Supplementary material]);first-title();flow(s("supplement"));if available("supplement"){refs()}}
  else if mode=="abstract" {first-title();abstract()}
  else if mode=="appendix" {appendices();if available("appendix"){refs()}}
  else if mode=="figures" {first-title(t:[Figures]);artwork(image)}
  else if mode=="tables" {first-title(t:[Tables]);artwork(table)}
  else if mode=="figure-captions" {first-title(t:[Figure legends]);artwork(image,legends:true);parbreak();s("figure-captions")}
  else if mode=="highlights" {first-title(t:[Highlights]);first-title();s("highlights")}
  else if mode=="graphical-abstract" {first-title(t:[Graphical abstract]);first-title();s("graphical-abstract")}
  else {
    first-title()
    if named{ident()}
    if mode=="manuscript" {
      show ref: r=>context {
        let f=r.element
        if f!=none and f.func()==figure and f.kind in (image,table) {
          let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
          [#f.supplement #numbering(f.numbering,n)]
        } else {r}
      }
      show figure.where(kind:image): set figure(alt:"Figure is supplied in a separate file.")
      show figure.where(kind:image): mark
      show figure.where(kind:table): set figure(alt:"Table is supplied in a separate file.")
      show figure.where(kind:table): mark
      flow(s("body"))
    } else {
      abstract()
      flow(s("body"))
    }
    if named{private()}
    section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process","ai-declaration")
    refs()
    if mode in ("review-copy","anonymous-complete"){appendices()}
    if mode in ("review-copy","anonymous-complete"){
      section("Supplementary material","supplement")
      section("Additional figures","figures")
      section("Additional tables","tables")
      section("Figure captions","figure-captions")
      section("Highlights","highlights")
      section("Graphical abstract","graphical-abstract")
    } else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
      if slots.at("figures", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Additional figures: Submit this separately. Select “Separate figures” under Export file to create it.", "附加图需另交。请在“导出文件”中选择“独立图件”生成文件。", "附加圖須另行提交。請在「匯出檔案」中選擇「獨立圖件」產生檔案。")))
    }
      if slots.at("tables", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Additional tables: Submit this separately. Select “Separate tables” under Export file to create it.", "附加表需另交。请在“导出文件”中选择“独立表件”生成文件。", "附加表須另行提交。請在「匯出檔案」中選擇「獨立表件」產生檔案。")))
    }
    }
  }
  if mode=="manuscript" and available("highlights") {local-notice("Highlights: Select “Highlights” to export the separate file.","研究亮点：请选择“研究亮点”导出独立文件。","研究亮點：請選擇「研究亮點」匯出獨立檔案。")}
  if mode=="manuscript" and available("graphical-abstract") {local-notice("Graphical abstract: Select “Graphical abstract” to export the separate file.","图形摘要：请选择“图形摘要”导出独立文件。","圖形摘要：請選擇「圖形摘要」匯出獨立檔案。")}
}
