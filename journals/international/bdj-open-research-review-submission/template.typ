#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"main")
  let kind=m("article_type",d:"article")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let corr=people.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let first=people.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
  set document(title:meta.title,author:people.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:19pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:6pt,spacing:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:6pt,spacing:6pt)
  show footnote.entry:set par(leading:6pt,spacing:6pt)
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(t,k)=if named and has(s(k)){section(t,k)}else{section(t,k+"-blind")}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    if people.len()>0{
      block(width:100%,people.map(a=>[
        #a.name#if orgs.len()>0 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if corr.contains(a){super("*")}
      ]).join([, ]))
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    for a in corr{
      block(width:100%,[*Correspondence to:* #a.name#if has(a.at("email",default:"")){[; Email: #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("phone",default:"")){[; #a.phone]}])
    }
  }
  let abstract()={
    let fields=(("Objective/aim","abstract-objective"),("Materials and Methods","abstract-methods"),("Results","abstract-results"),("Discussion","abstract-discussion"),("Conclusions","abstract-conclusions"))
    if has(s("abstract")) or fields.any(x=>has(s(x.at(1)))){
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in fields{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n)])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  let manuscript()={s("body");s("tables");s("figures");appendix()}
  let capture(body)={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<display-item>])
      }
    }
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    show table:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(body)
  }
  let deferred(k)=context{
    for (i,r) in query(<display-item>).map(m=>m.value).filter(r=>r.kind==k).enumerate(){
      if i>0{pagebreak(weak:true)}
      set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
      oni-figure(r.body,kind:image,caption:r.title)
      if has(r.translated){block(r.translated)}
      if has(r.note){block(r.note)}
      if has(r.footnotes){r.footnotes}
    }
  }
  let supplements()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("supplement")){s("supplement")}
  }
  if mode=="cover"{heading[Cover letter];title();identity();if named{s("cover-letter")}}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<source-note>).any(m=>m.value==f.note.location()){f}
    heading[Figures]
    capture(manuscript())
    deferred(image)
  }
  else if mode=="supplement"{heading[Supplementary information];title();supplements();refs()}
  else{
    title();identity();abstract()
    manuscript()
    safe([Ethics approval and informed consent],"ethics")
    section([Trial registration],"trial-registration")
    section([Key points],"key-points")
    if named{section([Acknowledgements],"acknowledgements")}
    safe([Funding],"funding")
    if named{section([Author contributions],"author-contributions")}
    safe([Competing interests],"competing-interests")
    safe([Data availability],"data-availability")
    safe([AI disclosure],"ai-declaration")
    refs()
    section([Additional figure legends],"figure-legends")
    if mode=="complete"{if has(s("supplement")){heading[Supplementary information];supplements()};if named{section([Cover letter],"cover-letter")}}
  }
}
