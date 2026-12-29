#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","data-sheet","vitae","cover","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:if g("short_track",d:false){11pt}else{12pt},lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:if g("short_track",d:false){14.3pt}else{15.6pt},spacing:if g("short_track",d:false){14.3pt}else{15.6pt},justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:false)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:if g("short_track",d:false){11pt}else{12pt},weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:if g("short_track",d:false){11pt}else{12pt})
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
  }
  let jel() = {
    if has(g("jel_codes")) {block([#emph[JEL classification:] #g("jel_codes")])}
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)

    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false)) {
        block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
      }
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:if g("short_track",d:false){11pt}else{12pt},leading:if g("short_track",d:false){14.3pt}else{15.6pt},entry-spacing:if g("short_track",d:false){14.3pt}else{15.6pt})
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let bio()=if named{
    if has(s("vitae")){heading(numbering:none)[Author biographies];s("vitae")}
  }
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    if false and (available("ethics") or available("consent-participate") or available("consent-publication") or available("conflicts") or available("funding") or available("data-availability")) {
      heading(numbering:none)[Statements and Declarations]
    }
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
  }


  set heading(numbering:"1.1")

  let appendix() = context {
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

  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    appendix()
  }

  set footnote.entry(separator:none) if mode in ("figures-file","tables-file","legends-file")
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
      show pagebreak:none
      pdf.artifact([#s("body") #s("tables") #s("figures") #appendix()])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else if k==table{
        if x.n!=none or x.title!=none{block(width:100%,below:6pt,sticky:true,[#if x.n!=none{strong([#x.supplement #x.n: ])}#if x.title!=none{x.title}])}
        x.body
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="vitae"{first-title();bio()}
  else if mode=="title" {first-title(); if named {ident();private()}}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else if mode=="supplement" {suppl();if available("supplement") or available("appendix"){refs()}}
  else if mode=="highlights" {first-title(t:[Highlights]);first-title();s("highlights")}
  else if mode=="graphical-abstract" {first-title(t:[Graphical abstract]);first-title();s("graphical-abstract")}
  else if mode=="figures-file" {heading(numbering:none)[Figures];artwork(image)}
  else if mode=="tables-file" {heading(numbering:none)[Tables];artwork(table)}
  else if mode=="legends-file" {heading(numbering:none)[Figure legends];artwork(image,legends:true);parbreak();s("figure-legends")}
  else {
    first-title()
    if named{ident()}
    abstract()
    jel()
      flow(s("body"))
      appendix()
    if not named {section("Data availability","data-availability-blind")}else{section("Anonymous data availability","data-availability-blind")}
    if named{private()}
    section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",if not named{"ai-declaration-blind"}else if available("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"})
    refs()
    section("Tables","tables")
    section("Figures","figures")
    section("Figure legends","figure-legends")
    if mode=="review-copy" {bio();section("Supplementary material","supplement");section("Highlights","highlights");section("Graphical abstract","graphical-abstract")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    let lang=meta.at("lang",default:"en-US")
    let localized(en,zh,tw)=if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
    if named and omitted-slot("vitae") {omission-notice(localized("Author biographies are submitted separately. Select Author biographies to export them.","作者简介需另交，请选择独立作者简介导出。","作者簡介需另交，請選擇獨立作者簡介匯出。"))}
    if omitted-slot("supplement") {omission-notice(localized("Supplementary material is not included in this manuscript. Select Supplementary material to view or export it.","本稿件不包含补充材料。请选择“独立补材”查看或导出。","本稿件不包含補充資料。請選擇「獨立補充資料」查看或匯出。"))}
    if omitted-slot("highlights") {omission-notice(localized("Highlights are submitted separately. Select Highlights to view or export them.","研究亮点需单独提交。请选择“研究亮点”查看或导出。","研究亮點需獨立提交。請選擇「研究亮點」查看或匯出。"))}
    if omitted-slot("graphical-abstract") {omission-notice(localized("The graphical abstract is submitted separately. Select Graphical abstract to view or export it.","图形摘要需单独提交。请选择“图形摘要”查看或导出。","圖形摘要需獨立提交。请選擇「圖形摘要」查看或匯出。"))}
  }
}
