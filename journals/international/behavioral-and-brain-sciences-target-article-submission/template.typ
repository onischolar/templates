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
  let named=not meta.is_blind and mode in ("manuscript","complete","commentators","rationale")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)

  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")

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
  let word-counts()={
    pair([Abstract word count],g("abstract_word_count"));pair([Main text word count],g("main_word_count"));pair([References word count],g("references_word_count"));pair([Total word count],g("total_word_count"))
  }
  let identity()=if named{
    for (i,a) in authors.enumerate(){
      block(width:100%,sticky:true,strong(a.name))
      for u in units(a){u;parbreak()}
      pair([Email],a.at("email",default:""))
      pair([Homepage],g("author_homepages").split(";").at(i,default:""))
    }
  }
  let abstract-part()={
    field([Short abstract],s("abstract-short"))
    field([Long abstract],s("abstract"))
    pair([Keywords],meta.keywords_list.sorted().join("; "))
  }
  let declarations()={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"))}
    heading(numbering:none)[Financial support]
    if named and has(s("funding")){s("funding")}else if not meta.is_blind{[Not declared.]}else{[Anonymized for review.]}
    heading(numbering:none)[Competing interests]
    if named and has(s("conflict-of-interest")){s("conflict-of-interest")}else if g("conflict_status")=="none"{[The author(s) declare none.]}else if meta.is_blind{[Anonymized for review.]}else{[Not declared.]}
    field([AI use declaration],if named{s("ai-disclosure")}else{s("ai-disclosure-blind")})
  }
  let content-body()=s("body")
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode not in ("figures","tables") {if f.kind==image and meta.at("figures_placement",default:"embedded")=="embedded"{f}else{block(width:100%,align(center,[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} #if f.kind==table{[appears after References.]}else{[is supplied as separate artwork.]}]))}}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables"){block([This table appears after References.])}])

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
      pdf.artifact({for k in ("body",if mode=="figures"{"figures"}else{"tables"}){s(k)};appendix(visible:false)})
    }
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body();s("tables");s("figures")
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
  if mode=="commentators"{title();if named{field([Suggested commentators],s("suggested-commentators"))}}
  else if mode=="rationale"{title();if named{field([Rationale for soliciting commentary],s("commentary-rationale"))}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("figures","tables"){artwork();if mode=="figures"{field([Figure legends],s("figure-legends"))}}
  else {
    word-counts();title();identity();abstract-part()
    if complete{content-body();s("tables");s("figures")}else{print-body();context{if query(<submission-art>).any(m=>m.value.kind==table){block([Tables appear after the references.])}}}
    declarations()
    refs()
    if not complete{replay(table);replay(image,legends:true)}
    field([Figure legends],s("figure-legends"))
    appendix()
    if sup-present {if complete{pagebreak(weak:true);supplement()}else{block([Supplementary material is uploaded separately.])}}
    if named and has(s("suggested-commentators")){if complete{field([Suggested commentators],s("suggested-commentators"))}else{block([Suggested commentators are submitted in a separate file.])}}
    if named and has(s("commentary-rationale")){if complete{field([Rationale for soliciting commentary],s("commentary-rationale"))}else{block([The rationale for soliciting commentary is submitted in a separate file.])}}
  }
}
