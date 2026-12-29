#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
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
  set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:1.8pt,below:1.8pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,underline(strong(upper(h.body))))
  show heading.where(level:2):h=>block(width:100%,sticky:true,strong(upper(h.body)))
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:1.8pt,below:1.8pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:1.8pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:.45in)}else{s("bib_manual")}
  }
  let title-declarations()={field([Sources of support],s("funding"));field([Author contributions],s("author-contributions"));field([CRediT],s("credit"));field([Ethical approval],s("ethics"));field([Consent],s("consent"));field([Data availability],s("data-availability"))}
  let titlepage(decl:true)={
    title()
    if named {
      for (i,a) in authors.enumerate(){
        [#a.name#if has(g("author_degrees").split(";").at(i,default:"")){[, #g("author_degrees").split(";").at(i,default:"")]}];parbreak()
        for u in units(a){u;parbreak()}
        if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      }
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"));pair([Fax],g("fax"));pair([Running title],g("running_title"));pair([Text word count],g("word_count"))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    if has(s("abstract")) or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions",).any(k=>has(s(k))){heading(numbering:none)[Abstract];s("abstract");parbreak();pair([Objective],s("abstract-objective"));pair([Methods],s("abstract-methods"));pair([Results],s("abstract-results"));pair([Conclusions],s("abstract-conclusions"))}
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let content-body()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"));field([Ethical approval],s("anonymous-ethics"),level:2)
    if has(s("body")){s("body");parbreak()}
    field([Results],s("results"))
    field([Limitations],s("limitations"));field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
  }
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode not in ("figures","tables") {block(width:100%)[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} is supplied separately. Select Export mode → #if f.kind==table{[Separate tables]}else{[Separate figures]}.]}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables") {[Unnumbered table is supplied separately. Select Export mode → Separate tables.]}])

  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}

      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:kind==table or legends,[#strong[#item.supplement #item.lab.] #if item.title!=none{item.title}])}
      if legends {caption;} else if kind==table {caption;item.body} else if images-only {if item.n!=none{block([#item.supplement #item.lab])};align(center,item.body)} else {align(center,item.body);caption;}
      if not images-only or kind==table {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        if item.footnotes!=none{item.footnotes}
      }
    }
  }
  let appendix-body(visible:true)=context if has(s("appendix")){
    let regular=here()
    if visible{pagebreak(weak:true)}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"Appendix A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A.1",counter(heading).get().at(0,default:1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().at(0,default:1),n))])
    show heading.where(level:1):h=>context{let letter=numbering("A",counter(heading).get().at(0,default:1));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);if visible{block(width:100%,sticky:true,strong([Appendix #letter. #h.body]))}}
    s("appendix");parbreak()
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){context{c.update(c.at(regular))}}
  }
  let print-appendix()={show figure.where(kind:image):record-art;show figure.where(kind:table):record-art;show table:record-table;appendix-body()}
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
      pdf.artifact({for k in ("introduction","methods","body","results","limitations","discussion","conclusions"){s(k)};appendix-body(visible:false)})
    }
    s(if mode=="figures"{"figures"}else{"tables"})
  }
  let hidden-slot(k)={
    show figure:f=>pdf.artifact([#metadata(none)])
    show table:none
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak):none
    show footnote:none
    show pagebreak:none
    pdf.artifact(s(k))
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body()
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
  else if mode=="graphical"{s("graphical-abstract")}
  else if mode=="cover" {title();if named{field([Cover letter],s("cover-letter"));}}
  
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables") {artwork()}
  else {
    if named{titlepage();pagebreak(weak:true)}else{title()}
    abstract-part()
    field([Abbreviations],s("abbreviations"))
    if named and (has(s("acknowledgements")) or has(s("funding"))){pagebreak(weak:true);heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak();s("funding");pagebreak(weak:true)}
    print-body()
    if has(s("conflict-of-interest")){field([Competing interests],s("conflict-of-interest"))}else if g("conflict_status")=="none"{field([Competing interests],[The authors declare none.])}
    field([AI use],s("ai-disclosure"))
    refs()
    print-appendix()
    if complete{replay(table);s("tables");replay(image);s("figures")}else{hidden-slot("tables");hidden-slot("figures");if has(s("tables")){[Tables are supplied separately. Select Export mode → Separate tables.];parbreak()};if has(s("figures")){[Figures are supplied separately. Select Export mode → Separate figures.];parbreak()}};field([Figure legends],s("figure-legends"))
    if has(s("graphical-abstract")){if complete{s("graphical-abstract")}else{[Graphical abstract is submitted separately. Select Export mode → Graphical abstract.]}}
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}}
  }
}
