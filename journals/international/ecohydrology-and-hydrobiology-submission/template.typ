#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contact=(authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>has(a.at("email",default:"")))).first(default:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){
      let kind=(research:[Original research],review:[Review article],short:[Short communication]).at(g("article_type",d:"research"),default:[Original research])
      if mode in ("main","complete","title-page"){block(width:100%,kind)}
      block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
    }
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==contact{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      if contact!=none{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Postal address],[#a.name: #a.address])}
        if a!=contact and has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])}
      }
      pair([Correspondence address],g("correspondence_address"))
      s("contact-details")
    }
  }
  let coi()={
    if has(safe("competing-interests")){section([Declaration of competing interests],safe("competing-interests"))}
    else if named and g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none,outlined:false)[Declaration of competing interests]
      [The authors declare no competing interests.]
    }
  }
  let statements()={
    coi()
    section([Ethical statement],safe("ethics-statement"))
    if named{section([Acknowledgements],s("acknowledgements"))}
    section([Funding body],safe("funding"))
  }
  let has-statements()=has(safe("competing-interests")) or (named and g("conflict_status",d:"unspecified")=="none") or has(safe("ethics-statement")) or (named and has(s("acknowledgements"))) or has(safe("funding"))
  let refs()={
    if not has(s("bibliography")) and not has(s("bib_manual")){return}
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(start,stop).join()
      }
    }
  }
  let table-body(body,caption)=context{
    let start=here()
    counter("eco-local-note").update(0)
    {
      show footnote:f=>{
        counter("eco-local-note").step()
        context{
          let mark=str(counter("eco-local-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<eco-table-note>]
        }
      }
      body
    }
    v(6pt,weak:true)
    caption
    context for m in query(selector(<eco-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show footnote.entry:e=>context{
    if not query(<eco-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      table-body(p.body,p.captions)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let supplement()={
    heading(numbering:none,outlined:false)[Supplementary material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplementary")
    section([Supplementary file captions],s("supplementary-caption"))
  }
  if mode=="title-page"{
    title()
    if named{section([Acknowledgements],s("acknowledgements"));coi()}
    return
  }
  if mode=="authors-statements"{
    title()
    heading(numbering:none,outlined:false)[Authors’ Statements]
    statements()
    return
  }
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="highlights"{section([Highlights],s("highlights"));return}
  if mode=="graphical-abstract"{section([Graphical abstract],s("graphical-abstract"));return}
  if mode=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  title()
  if has(s("abbreviations")){footnote(s("abbreviations"))}
  section([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  s("body")
  s("tables")
  s("figures")
  appendix()
  section([Additional figure captions],s("figure-legends"))
  section([Data availability],safe("data-availability"))
  section([CRediT authorship contribution statement],safe("author-contributions"))
  if mode=="complete"{statements()}
  else if has-statements(){block[Authors’ Statements are supplied as a separate file.]}
  section([Declaration of generative AI and AI-assisted technologies],safe("ai-declaration"))
  refs()
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    section([Highlights],s("highlights"))
    section([Graphical abstract],s("graphical-abstract"))
    if named{section([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block[Supplementary material and its captions are supplied separately.]}
    if has(s("highlights")){block[Highlights are supplied as a separate file.]}
    if has(s("graphical-abstract")){block[The graphical abstract is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
