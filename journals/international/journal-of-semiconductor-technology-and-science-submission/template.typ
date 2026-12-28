#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let orgs=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().filter(has).dedup()
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if orgs.len()>1 and has(marks(a)){super(marks(a))}]).join([, ],last:[, and ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  let running=if has(g("running_title")){g("running_title")}else{meta.title}
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(width:210mm,height:280mm,margin:(x:20mm,top:26mm,bottom:19mm),columns:2,header:context {
    set text(size:8pt)
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    let n=counter(page).get().first()
    let short=if running.len()>84{running.slice(0,82).split(" ").slice(0,-1).join(" ")+"…"}else{running}
    if n==1{
      grid(columns:(1fr,auto),align:(left,right),[JOURNAL OF SEMICONDUCTOR TECHNOLOGY AND SCIENCE],[ISSN (Print) 1598-1657#linebreak()ISSN (Online) 2233-4866])
    }else{
      grid(columns:(1fr,auto),align:(left,right),if calc.odd(n){[JOURNAL OF SEMICONDUCTOR TECHNOLOGY AND SCIENCE]}else{[#if authors.len()>0{upper(authors.first().name);if authors.len()>1{[ et al.]};[: ]}#upper(short)]},str(n))
    }
  })
  set columns(gutter:7mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:4.4pt,spacing:4.4pt,justify:true,first-line-indent:(amount:10pt,all:true))
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",..n.pos())}else if n.pos().len()==2{numbering("1.",n.pos().last())}else{numbering("(a)",n.pos().last())})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:10pt,below:6pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1): hd=>context block(width:100%,sticky:true,align(center,[
    #if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()));h(7pt)}
    #upper(hd.body)
  ]))
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show ref: r=>context {
    let e=r.element
    if e!=none and e.func()==heading and e.numbering!=none and e.level>1 and e.supplement!=[Appendix]{
      let n=counter(heading).at(e.location())
      let stem=[#numbering("I",n.first()).#numbering("1",n.at(1))]
      let sub=if n.len()>2{[.#numbering("a",n.at(2))]}else{[]}
      link(e.location(),[Section #stem#sub])
    }else if e!=none and e.func()==math.equation{
      link(e.location(),[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  set table(stroke:.4pt,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:9pt,leading:3pt,entry-spacing:5pt,hanging-indent:15pt)}else{m}
    }
  }
  let affiliations()={
    set text(size:8pt)
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    let dates=(("received",g("received")),("reviewed",g("reviewed")),("accepted",g("accepted"))).filter(x=>has(x.at(1)))
    if dates.len()>0{block(width:100%,[Manuscript #dates.map(x=>x.at(0)+" "+x.at(1)).join("; ")])}
    if not meta.is_blind{
      for (i,u) in orgs.enumerate(){block(width:100%,[#if orgs.len()>1{super(str(i+1));h(2pt)}#u])}
      for a in authors{
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(s("contact-details")){s("contact-details")}
    }
  }
  let front-title()={
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    if has(meta.title){block(width:100%,above:14pt,below:13pt,align(center,text(size:20pt,weight:"bold",meta.title)))}
    if authors.len()>0{block(width:100%,below:18pt,align(center,text(size:11pt,weight:"bold",names)))}
  }
  let front-abstract()={
    if has(s("abstract")) or terms.len()>0{
      line(length:100%,stroke:.5pt)
      pad(x:4mm,top:6pt,bottom:6pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,justify:true,leading:4pt,spacing:4pt)
        if has(s("abstract")){block(width:100%,[#strong(emph[Abstract:]) #s("abstract")])}
        if terms.len()>0{block(width:100%,above:9pt,[#strong(emph[Index terms:]) #terms.join(", ")])}
      })
      line(length:100%,stroke:.5pt)
    }
  }
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or terms.len()>0{
    context {
      let f={front-title();front-abstract()}
      if measure(f,width:170mm).height < 550pt {place(top,scope:"parent",float:true,f)}
      else{place(top,scope:"parent",float:true,front-title());front-abstract()}
    }
  }
  if (not meta.is_blind and (orgs.len()>0 or authors.any(a=>has(a.at("email",default:""))) or has(g("correspondence_address")) or has(s("contact-details")))) or has(g("received")) or has(g("reviewed")) or has(g("accepted")){
    context {
      let unit=block(width:100%,stroke:(top:.4pt,bottom:.4pt),inset:(y:3pt),affiliations())
      if measure(unit,width:81mm).height < 150pt{place(bottom,float:true,unit)}
      else{unit}
    }
  }
  s("body");parbreak()
  section("tables","Tables")
  section("figures","Figures")
  if not meta.is_blind{
    section("acknowledgements","Acknowledgments")
    section("funding","Funding")
    section("competing-interests","Conflicts of interest")
  }
  section("data-availability","Data availability")
  bib()
  if has(s("appendix")){
    let a=s("appendix");let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    a;parbreak()
  }
  if not meta.is_blind{section("author-biographies","Author biographies")}
}
