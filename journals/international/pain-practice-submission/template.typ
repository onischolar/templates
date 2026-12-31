#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("reproduction-permission","authors-checklist","sponsor-role","helsinki-statement","animal-ethics","reporting-guidelines","ethical-statement","data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let ca=a.filter(x=>x.at("corresponding",default:false))
    let c=ca.slice(0,calc.min(1,ca.len()))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in c{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    for x in author-notes{block([#x.name: #if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}
    if equal.len()>0{block([Equal contribution: #equal.map(x=>x.name).join(" and ") contributed equally to this work.])}
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:if g("document_part")=="tables" and g("phase")=="revision"{none}else{"1"},number-align:bottom+right)
  set text(lang:"en",region:"US",font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  let revision=g("phase",d:"initial")=="revision"
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):h=>block(width:100%,sticky:true,above:6pt,below:6pt,emph(h.body))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:.45pt,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{if kind==image{strong([#x.supplement #x.n #if x.title!=none{x.title}])}else{[#x.supplement #x.n #if x.title!=none{x.title}]}}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(math.equation).update(0)
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
    if not meta.is_blind and has(g("reprint_contact")){block([Reprint requests: #g("reprint_contact")])}
    if has(g("word_count")){block([Main text word count: #g("word_count")])}

  }
  let extras()={
    if has(s("ethics-statement")){parbreak();block([*Ethical approval:* #s("ethics-statement")])}
    if has(s("consent-participate")){block([*Informed consent:* #s("consent-participate")])}
    if has(s("helsinki-statement")){block([*Declaration of Helsinki:* #s("helsinki-statement")])}
    if has(s("animal-ethics")){block([*Animal research ethics:* #s("animal-ethics")])}

  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology])
    set heading(numbering:none)
    let done=false
    for e in nodes{e;if is-method(e) and not done{extras();done=true}}
    if not done{extras()}
  }
  let statements()={
    sec("data-availability",[Data availability statement]);sec("funding",[Funding statement])
    sec("competing-interests",[Conflict of interest]);sec("ethics-statement",[Ethics approval])
    sec("consent-participate",[Patient consent]);sec("reproduction-permission",[Permission to reproduce materials])
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    sec("consent-publication",[Consent to publish])
    sec("ai-declaration",[AI disclosure])
    sec("author-contributions",[Author contributions])
  }
  if part=="title-page"{title-page();statements();return}
  if part=="checklist"{title-line();sec("authors-checklist",[Author checklist]);return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);if has(g("word_count")){block([Word count: #g("word_count")])};sec("competing-interests",[Conflict of interest]);sec("ai-declaration",[AI disclosure])};return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    if part!="supplement"{source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
    if part=="supplement"{sec("supplementary",[Supporting information]);bib([References],12pt,15.6pt)}
    else{
      separate-art(if part=="tables"{table}else{image},legends:part=="captions")
      if part=="captions"{s("figure-legends")}
    }
    return
  }
  title-page()
  let kind=g("article_type",d:"clinical")
  if has(s("abstract")) or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
    pagebreak(weak:true)
    heading(numbering:none,[Abstract])
    s("abstract")
    let ab=(("abstract-background",[Background]),("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    for (k,label) in ab{if has(s(k)){block([#strong(label): #s(k)])}}
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    s("abstract-registration");s("data-identifier")
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if has(s("body")) or has(s("figures")) or has(s("tables")){pagebreak(weak:true)}
  if revision{source-art({manuscript-body();s("tables");s("figures")},main:true)}else{manuscript-body();s("tables");s("figures")}
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);}
  sec("funding",[Acknowledgments: Research support])
  if not meta.is_blind and not has(s("funding")) and g("no_funding",d:false){block([*Funding:* None.])}
  sec("sponsor-role",[Role of the funding source])
  sec("ai-declaration",[Acknowledgments: AI disclosure])
  sec("reproduction-permission",[Permission to reproduce materials])
  sec("author-contributions",[Author contributions])
  if has(s("competing-interests")){sec("competing-interests",[Conflict of interest])}
  else if not meta.is_blind and g("conflict_status")=="none"{heading(numbering:none,[Conflict of interest]);[The authors have no conflicts of interest.]}
  sec("consent-publication",[Consent to publish])
  sec("data-availability",[Data availability])
  sec("reporting-guidelines",[Reporting checklist])
  sec("abbreviations",[Abbreviations])
  if revision{source-art(render-appendix(),main:true)}else{render-appendix()}
  if part=="preview"{sec("supplementary",[Supporting information]);sec("authors-checklist",[Author checklist])}
  else{if has(s("supplementary")){block([Supporting information is supplied separately.])};if has(s("authors-checklist")){block([Author checklist is supplied separately.])}}
  if revision and part!="preview"{
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){block([Figure legends are supplied separately.])}
  }
  if not meta.is_blind and has(s("cover-letter")) and part!="preview"{block([Cover letter is supplied separately.])}
  bib([References],12pt,15.6pt)
  if revision{
    context if query(<export-art>).any(x=>x.value.kind==table){
      pagebreak(weak:true)
      set page(numbering:none)
      separate-art(table)
    }
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      if part=="preview"{pagebreak(weak:true);heading(numbering:none,[Figure legends]);separate-art(image,legends:true);s("figure-legends")}
    }
    if part=="preview"{separate-art(image,tail:true)}
  }else if has(s("figure-legends")){sec("figure-legends",[Figure legends])}
  if not meta.is_blind and has(s("cover-letter")){if part=="preview"{sec("cover-letter",[Cover letter])}}
}
