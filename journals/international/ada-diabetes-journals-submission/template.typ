#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")), ("resource-availability", meta.at("anonymous_resource_availability", default: "")), ("ethical-statement", meta.at("anonymous_ethical_statement", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = meta.at(k, default: default)
  let blind = m("is_blind", default: false)
  let mode=m("document_mode",default:"complete")
  let journal = m("journal", default: "Diabetes")
  let diabetes = journal == "Diabetes"
  let docm = journal == "Diabetes, Obesity, and Cardiometabolic CARE"
  let art = m("article_type", default: "Original research")
  let no-abstract = art in ("Letter","Commentary / editorial","Images and reports")
  let authors = if blind { () } else { m("authors", default: ()) }
  let units = authors.map(a => {
    let us = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if us.len() > 0 { us } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: "us-letter", margin: 1in, numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt, justify: diabetes)
  set heading(numbering: none)
  show heading: set text(weight: "bold",size:12pt)
  show heading: set block(sticky: true, above: 15.6pt, below: 15.6pt)
  show heading.where(level:2): set text(style:"italic")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(label,value) = if has(value){block(width:100%, [#strong(label) #value])}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table or mode=="complete"{[is presented after the reference list.]}else{[is supplied separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let marks=("*","†","‡","§","||","¶","#")
          let mark=range(calc.floor((index - 1)/marks.len())+1).map(_=>marks.at(calc.rem(index - 1,marks.len()))).join()
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let cover = has(m("title")) or authors.len() > 0
  if mode in ("complete","main","title-page") and cover {
    align(center)[
      #if has(m("title")) {block(width:100%,strong(m("title")))}
      #field([Running title:],m("running_title"))
      #if authors.len() > 0 {
        block(width:100%,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          let degree=m("author_degrees").split(";").at(i, default:"")
          if not has(degree){ degree=a.at("degree",default:"") }
          [#a.at("name",default:"")#if docm and has(degree){[, #degree]}#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      #for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      #if not blind{
        for a in contacts{
          field([Corresponding author:],a.at("name",default:""))
          if diabetes{field([Affiliation:],a.at("affiliation",default:""))}
          field([Email:],a.at("email",default:""))
        }
        field([Telephone:],m("corresponding_telephone"))
      }
      #if not diabetes and has(m("social_summary")){field([X summary:],m("social_summary"))}
      #field([Word count:],m("word_count"))
      #field([Figures and tables:],m("figure_table_count"))
    ]
  }
  let abstract-and-highlights()={
  let abs-keys=("abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-discussion","abstract-conclusions","abstract-registration")
  let abs=has(s("abstract")) or abs-keys.any(k=>has(s(k)))
  let highlight-keys=("highlight-why","highlight-question","highlight-findings","highlight-implications")
  let highlight-labels=([Why did we undertake this study?],[What is the specific question(s) we wanted to answer?],[What did we find?],[What are the implications of our findings?])
  let hl=has(s("article-highlights")) or highlight-keys.any(k=>has(s(k)))
  if mode in ("complete","main") and cover and (abs or hl or has(s("introduction")) or has(s("body")) or has(s("methods"))){pagebreak(weak:true)}
  if abs {
    if not no-abstract{heading(numbering:none,[Abstract])}
    if has(s("abstract")){s("abstract")}
    let prisma=art=="Systematic review / meta-analysis" or (journal=="Diabetes Care" and art=="Review")
    let structured=not diabetes and not no-abstract and (prisma or art in ("Original research","Brief report"))
    let fields=if prisma{(("abstract-background",[Background:]),("abstract-objective",[Objective:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-discussion",[Discussion:]),("abstract-conclusions",[Conclusions:]),("abstract-registration",[Registration:]))}
      else{(("abstract-objective",[Objective:]),("abstract-background",[Background:]),("abstract-methods",[Research Design and Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]),("abstract-discussion",[Discussion:]),("abstract-registration",[Registration:]))}
    for (k,l) in fields {if has(s(k)){if not structured{s(k)}else{field(l,s(k))}}}
  }
  if hl {
    heading(numbering:none,[Article Highlights])
    for (i,k) in highlight-keys.enumerate(){if has(s(k)){list([#strong(highlight-labels.at(i)) #s(k)])}}
    if has(s("article-highlights")){s("article-highlights")}
  }
  }
  let plain(c)={
    if c.func()==text{c.text}
    else if c.has("children"){c.children.map(plain).join("")}
    else{""}
  }
  let section(label,key)=if has(s(key)){
    set par(spacing:24.6pt)
    show heading: set block(above:31pt,below:15.6pt)
    heading(numbering:none,label)
    s(key)
  }
  let availability()={
    if has(s("ethical-statement")){field([Ethical statement.],s("ethical-statement"))}
    if has(s("statistics")){field([Statistical analysis.],s("statistics"))}
    if has(s("sex-as-variable")){field([Sex as a biological variable.],s("sex-as-variable"))}
    if has(s("data-availability")) or has(s("resource-availability")){
      heading(level:2,numbering:none,[Data and Resource Availability])
      if has(s("data-availability")){s("data-availability")}
      if has(s("resource-availability")){s("resource-availability")}
    }
  }
  let body-content()={
  if has(s("introduction")){set par(spacing:24.6pt);s("introduction")}
  let body=s("body")
  if has(body){
    set par(spacing: 24.6pt)
    show heading: set block(above: 31pt, below: 15.6pt)
    show heading.where(level:1):it=>if not diabetes and lower(plain(it.body))=="introduction"{[]}else{it}
    if not has(s("methods")) and (has(s("data-availability")) or has(s("resource-availability")) or has(s("ethical-statement")) or has(s("statistics")) or has(s("sex-as-variable"))){
      let children=if body.has("children"){body.children}else{(body,)}
      let start=children.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(plain(x.body)) in ("methods","materials and methods","research design and methods","patients and methods"))
      let stop=if start==none{children.len()}else{
        let next=children.enumerate().find(((i,x))=>i>start and x.func()==heading and x.at("depth",default:1)==1)
        if next==none{children.len()}else{next.first()}
      }
      for (i,c) in children.enumerate(){
        if i==stop{availability()}
        c
      }
      if stop==children.len(){availability()}
    }else{body}
  }
  if has(s("methods")){
    section([Research Design and Methods],"methods")
    availability()
  }else if not has(body){availability()}
  section([Results],"results")
  section([Discussion],"discussion")
  section([Conclusions],"conclusions")
  }
  let combined()={body-content();s("tables");s("figures")}
  if mode=="title-page"{}
  else if mode=="figures"{capture(combined(),source-only:true);replay(image)}
  else if mode=="legends"{capture(combined(),source-only:true);replay(image,legends:true);section([Additional Figure Legends],"figure-legends")}
  else if mode=="tables"{capture(combined(),source-only:true);replay(table)}
  else if mode=="graphical"{set figure(numbering:none);section([Graphical Abstract],"graphical-abstract")}
  else if mode=="supplement"{
    counter(heading).update(0);set heading(numbering:"A.1")
    section([Appendix],"appendix")
    set figure(numbering:"S1");section([Supplemental Material],"supplementary")
    if has(s("bibliography")){heading(numbering:none,[References]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:0pt)}
  }
  else{
  abstract-and-highlights()
  capture(combined())
  let ack-keys=("author-contributions","equal-contribution","guarantor","acknowledgements","conflict-of-interest","funding","prior-presentation","ai-disclosure")
  if not blind and ack-keys.any(k=>has(s(k))){
    heading(numbering:none,[Acknowledgments])
    if has(s("acknowledgements")){s("acknowledgements")}
    for (k,label) in (("author-contributions",[Author contributions.]),("equal-contribution",[Equal contribution.]),("guarantor",[Guarantor.]),("conflict-of-interest",[Conflict of interest.]),("funding",[Funding.]),("prior-presentation",[Prior presentation.]),("ai-disclosure",[AI disclosure.])){
      if has(s(k)){field(label,s(k))}
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    {set par(leading:1.8pt,spacing:1.8pt,justify:true)
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:0pt)}
  }
  context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
  context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,legends:mode!="complete")
    if has(s("figure-legends")){s("figure-legends");parbreak()}
  }
  if mode=="main"{
    if has(s("appendix")) or has(s("supplementary")){[Supplemental material is supplied separately.];parbreak()}
    if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
  }else{
  if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1");section([Appendix],"appendix")}
  if has(s("graphical-abstract")){pagebreak(weak:true);{set figure(numbering:none);section([Graphical Abstract],"graphical-abstract")}}
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplemental Material])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplemental Figure],numbering:n=>[S#n])
    show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:n=>[S#n])
    s("supplementary")
  }
}
}
}
