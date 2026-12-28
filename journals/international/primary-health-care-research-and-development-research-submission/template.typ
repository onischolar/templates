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
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:13.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,strong(h.body))
  show heading.where(level:2):h=>block(width:100%,sticky:true,strong(h.body))
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:1.8pt,below:1.8pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:1.8pt,spacing:13.8pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:1.8pt,spacing:13.8pt,first-line-indent:0pt)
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
  let funding-value=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.]}
  let conflict-value=if has(s("conflict-of-interest")){s("conflict-of-interest")}else if g("conflict_status")=="none"{[None.]}
  let review-value(k,safe)=if named{s(k)}else{s(safe)}
  let title-declarations()={field([Acknowledgements],s("acknowledgements"));field([Financial Support],funding-value);field([Conflict(s) of Interest],conflict-value);field([Ethical Standards],s("ethics"));field([Consent],s("consent"));field([AI use],s("ai-disclosure"))}
  let titlepage(decl:true)={
    title()
    if named {
      for (i,a) in authors.enumerate(){
        [#a.name#if has(g("author_degrees").split(";").at(i,default:"")){[, #g("author_degrees").split(";").at(i,default:"")]}];parbreak()
        pair([Post during research],g("author_positions").split(";").at(i,default:""));pair([Current appointment],g("author_appointments").split(";").at(i,default:""))
        for u in units(a){u;parbreak()}
        if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      }
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"));pair([Running title],g("running_title"));pair([Text word count],g("word_count"))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    let fields=(("abstract-objective",[Aim]),("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Findings]))
    if has(s("abstract")) or fields.any(((k,l))=>has(s(k))){heading(numbering:none)[Abstract];s("abstract");parbreak();for(k,l) in fields{pair(l,s(k))}}
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let content-body()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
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
    if mode not in ("figures","tables","figure-legends") {block(width:100%)[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} is supplied separately. Select Export mode → #if f.kind==table{[Separate tables]}else{[Separate figures and Separate figure captions]}.]}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables","figure-legends") {[Unnumbered table is supplied separately. Select Export mode → Separate tables.]}])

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
  let appendix-body(visible:true)=if has(s("appendix")){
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
  }
  let print-appendix()={show figure.where(kind:image):record-art;show figure.where(kind:table):record-art;show table:record-table;appendix-body()}
  let artwork()={
    set footnote.entry(separator:none)
    show footnote.entry:entry=>context{if not query(<source-footnote>).any(m=>m.value==entry.note.location()){entry}}
    title()
    replay(if mode=="tables"{table}else{image},legends:mode=="figure-legends",images-only:mode=="figures")
    {
      show figure:f=>if (mode in ("figures","figure-legends") and f.kind==image) or (mode=="tables" and f.kind==table){record-art(f)}
      show table:t=>if mode=="tables"{record-table(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("introduction","methods","body","results","limitations","discussion","conclusions"){s(k)};s("tables");s("figures");appendix-body(visible:false)})
    }
    if mode=="figure-legends"{s("figure-legends")}
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body();s("tables");parbreak();s("figures");parbreak()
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
  else if mode=="cover" {title();field([Cover letter],s("cover-letter"))}
  
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables","figure-legends") {artwork()}
  else {
    if named{titlepage(decl:false)}else{title()}
    abstract-part()
    if complete {content-body();s("tables");s("figures");s("figure-legends");appendix-body()}
    else {print-body();print-appendix();if has(s("figure-legends")){[Figure captions are submitted separately. Select Export mode → Separate figure captions.]}}
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Financial Support],funding-value)
      field([Conflict(s) of Interest],conflict-value)
    }else{
      if g("funding_status")=="none"{field([Financial Support],[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.])}
      if has(s("anonymous-conflict-of-interest")){field([Conflict(s) of Interest],s("anonymous-conflict-of-interest"))}else if g("conflict_status")=="none"{field([Conflict(s) of Interest],[None.])}
    }
    field([Ethical Standards],review-value("ethics","anonymous-ethics"))
    field([Consent],review-value("consent","anonymous-consent"))
    field([AI use],review-value("ai-disclosure","anonymous-ai-declaration"))
    refs()
    if has(s("cover-letter")){block(above:8pt)[The cover letter is submitted separately. Select Export mode → Cover letter.]}
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Supplementary material.]}}
  }
}
