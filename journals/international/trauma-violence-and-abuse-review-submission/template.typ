#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let apa-layout(p)={
    p.words
    if p.number!=none or p.title!=none{block(width:100%,sticky:true,below:6pt,[#if p.number!=none{strong(p.number);linebreak()}#if p.title!=none{emph(p.title)}])}
    if p.translated!=none{block(p.translated)}
    p.body
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  show: oni-figures.with(layout:apa-layout)
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover","biography")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt)

  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.] #h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]] #h(.3em)]
  set figure(gap:6pt)
  set figure.caption(position:top)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.45in)}else{s("bib_manual")}
  }
  let required(label,value)={heading(level:2,numbering:none,label);if has(value){value}else{[Not applicable]};parbreak()}
  let title-declarations()={field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"));heading(numbering:none)[Statements and Declarations];required([Ethical considerations],s("ethics"));required([Consent to participate],s("consent"));required([Consent for publication],s("consent-publication"));required([Declaration of conflicting interest],s("conflict-of-interest"));required([Funding statement],s("funding"));required([Data availability],s("data-availability"));field([AI use declaration],s("ai-disclosure"))}
  let titlepage(decl:true)={
    set par(first-line-indent:0pt)
    title()
    if named {
      for (i,a) in authors.enumerate(){
        [#a.name #let t=g("author_titles").split(";").at(i,default:"");#if has(t){[, #t]}];parbreak()
        for u in units(a){u;parbreak()}
        if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      }
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"));pair([Word count],g("word_count"));pair([Abstract word count],g("abstract_word_count"));pair([Keywords],meta.keywords_list.join("; "))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    field([Abstract],s("abstract"))
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    pair([Abstract word count],g("abstract_word_count"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let content-body()={oni-run-in-headings(s("body"));field([Diversity],s("diversity"))}
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode not in ("figures","tables") {block(width:100%,align(center,[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} is submitted separately.]))}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables"){block([This table is submitted separately.])}])

  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}

      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:true,[#strong[#item.supplement #item.lab]#linebreak()#if item.title!=none{emph(item.title)}])}
      if legends {caption;} else if kind==table {caption;item.body} else if images-only {if item.n!=none{block([#item.supplement #item.lab])};align(center,item.body)} else {caption;align(center,item.body);}
      if not images-only or kind==table {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        if item.footnotes!=none{item.footnotes}
      }
    }
  }
  let appendix(visible:true)=if has(s("appendix")){
    if visible{pagebreak(weak:true)}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"Appendix A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A.1",counter(heading).get().at(0,default:1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().at(0,default:1),n))])
    show heading.where(level:1):h=>context{let letter=numbering("A",counter(heading).get().at(0,default:1));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);if visible{block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix #letter]#linebreak()#strong(h.body)]))}}
    s("appendix");parbreak()
  }
  let artwork()={
    set footnote.entry(separator:none)
    show footnote.entry:entry=>context{if not query(<source-footnote>).any(m=>m.value==entry.note.location()){entry}}
    title()
    replay(if mode=="figures"{image}else{table},images-only:mode=="figures" and false)
    {
      show figure:f=>if (mode=="figures" and f.kind==image) or (mode=="tables" and f.kind==table){record-art(f)}
      show table:t=>if mode=="tables"{record-table(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("body","diversity",if mode=="figures"{"figures"}else{"tables"}){s(k)};appendix(visible:false)})
    }
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body();s("tables");s("figures");appendix()
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let sup-present=("supplementary","supplementary-references").any(k=>has(s(k)))
  if mode=="title-page"{titlepage()}
  else if mode=="biography"{title();if named{field([Author biographies],s("biography"))}}
  else if mode=="cover" {titlepage(decl:false);if named{field([Cover letter],s("cover-letter"));field([Ethical approval],s("ethics"));field([Conflict of interest],s("conflict-of-interest"))}}
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables") {artwork();if mode=="figures"{field([Figure legends],s("figure-legends"))}}
  else {
    if named{titlepage(decl:complete);if ("abstract","body").any(k=>has(s(k))){pagebreak(weak:true)}}else{title()}
    abstract-part()
    if complete{content-body();refs();s("tables");s("figures");field([Figure legends],s("figure-legends"));appendix()}
    else{print-body();context{if query(<submission-art>).len()>0{block([Figures and tables are submitted as separate files.])}};refs();if has(s("figure-legends")){block([Figure legends are included in the separate figures file.])};if named and ("acknowledgements","funding","conflict-of-interest","ethics","consent","consent-publication","author-contributions","data-availability","ai-disclosure").any(k=>has(s(k))){block([Identifying declarations are included in the separate title page.])}}
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately.]}}
    if named and has(s("biography")){if complete{field([Author biographies],s("biography"))}else{block([Author biographies are submitted separately.])}}
  }
}
