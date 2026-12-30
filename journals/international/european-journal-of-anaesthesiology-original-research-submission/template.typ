#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"complete")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:2):set text(style:"italic")
  set table(stroke:(x:none,y:0.5pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[ ])
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()={
    if has(meta.title){block(width:100%,below:lead,sticky:authors.len()>0,strong(meta.title))}
    if named{
      if authors.len()>0{
        authors.map(a=>[
          #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        ]).join([, ]);parbreak()
      }
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{
        field([Correspondence to:],a.name)
        field([Email:],a.at("email",default:""))
      }
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if named{
      field([Correspondence address:],m("correspondence_address"))
      field([Reprint requests:],m("reprints_address"))
      for a in authors{field([Present address (#a.name):],a.at("present_address",default:""))}
    }
    field([Short title:],m("short_title"))
  }
  let pieces=(("abstract-background",[Background]),("abstract-objectives",[Objectives]),("abstract-design",[Design]),("abstract-setting",[Setting]),("abstract-participants",[Patients / participants]),("abstract-interventions",[Interventions]),("abstract-outcomes",[Main outcome measures]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  let summary()={
    if has(s("abstract")) or pieces.any(p=>has(s(p.first()))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in pieces{if has(s(k)){field(label,s(k))}}
      field([Trial registration:],safe("trial-registration"))
    }
  }
  let methods-statements()={field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
  let body-content()={
    let doc=s("body");let found=false
    let required=has(safe("ethics")) or has(safe("consent"))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method(x)=x.func()==heading and x.depth==1 and lower(number-text(x.body)).contains("method")
    let has-methods=nodes.any(method)
    for e in nodes{
      if required and not found and not has-methods and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion","conclusion","conclusions"){
        heading(numbering:none,[Methods]);methods-statements();found=true
      }
      e
      if not found and method(e){methods-statements();found=true}
    }
    if not found and required{heading(numbering:none,[Methods]);methods-statements()}
    s("tables")
    s("figures")
  }
  let decl(label,value,none-confirmed:false,private:false)={
    if has(value){field(label,value)}
    else if not named and private{field(label,[Withheld for anonymous review.])}
    else if named and none-confirmed{field(label,[none.])}
    else{strong(label);parbreak()}
  }
  let acknowledgments()={
    heading(numbering:none,[Acknowledgements relating to this article])
    decl([Assistance with the study:],if named{s("acknowledgements")}else{none},none-confirmed:m("no_assistance",default:false),private:true)
    decl([Financial support and sponsorship:],safe("funding"),none-confirmed:m("no_funding",default:false),private:true)
    decl([Conflicts of interest:],safe("conflict-of-interest"),none-confirmed:m("no_conflict",default:false),private:true)
    decl([Presentation:],if named{m("meeting_presentation")}else{none},none-confirmed:m("no_presentation",default:false),private:true)
    field([Data availability:],safe("data-availability"))
    if named{part("ai-disclosure",[Declaration of generative AI])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<eja-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<eja-art>])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<eja-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let mark(n)=if n<=6{("*","**","†","‡","§","¶").at(n - 1)}else{("†","‡","§","¶").at(calc.rem(n - 7,4))*(2+calc.floor((n - 7)/4))}
  let replay(kind,graphics:false)=context for (i,p) in query(<eja-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("eja-note").update(0)
      {
        show footnote:f=>{counter("eja-note").step();context [#mark(counter("eja-note").get().first())#metadata(f.location())<eja-hidden-note>]}
        p.body
      }
      if p.note!=none{block(p.note)}
      for (j,n) in notes-of(p.body).enumerate(){block(width:100%,[#mark(j+1) #n])}
    }else{
      if graphics{align(center,p.body)}
      if label!=none{block(width:100%,label)}
    }
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }
  show footnote.entry:e=>context if not query(<eja-hidden-note>).any(m=>m.value==e.note.location()){e}
  let supp()={
    set figure(numbering:"S1")
    set heading(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("appendix",[Appendix])
    part("supplementary",[Supporting information])
  }
  if mode=="title"{title()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    capture(body-content(),only:true)
    replay(image,graphics:true)
    s("figure-legends")
  }else if mode=="supporting"{supp()}
  else{
    title()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    summary()
    if has(s("abstract")) or pieces.any(p=>has(s(p.first()))) or has(safe("trial-registration")){pagebreak(weak:true)}
    capture(body-content())
    pagebreak(weak:true)
    acknowledgments()
    pagebreak(weak:true)
    refs()
    context if query(<eja-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<eja-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Captions for Figures])
      replay(image,graphics:mode=="complete")
      s("figure-legends")
    }
    part("supporting-information-captions",[Supplemental Digital Content])
    part("sdc-list",[List of Supplemental Digital Content])
    if mode=="complete"{supp()}
    else if has(s("appendix")) or has(s("supplementary")){[Supporting information is supplied separately.]}
  }
}
