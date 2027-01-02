#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let part=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contact=(authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>has(a.at("email",default:"")))).first(default:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:g("paper_size",d:"a4"),margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==contact{super("*")}#if has(a.at("present_address",default:"")){footnote([#if has(a.at("note",default:"")){[#a.note; ]}Present address: #a.present_address])}else if has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      if contact!=none{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
      for a in authors{
        let details=(
          if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){[Address: #a.address]},
          if a!=contact and has(a.at("email",default:"")){[Email: #a.email]},
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid]},
        ).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
      pair([Correspondence address],g("correspondence_address"))
      pair([Correspondence telephone],g("correspondence_phone"))
      s("contact-details")
      if has(s("group-authorship")){block(width:100%,[On behalf of #s("group-authorship")])}
    }
    pair([Running title],g("running_title"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt)}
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
  if part=="title-page"{title();return}
  if part=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  if part=="supplement"{title();section([Supplementary material],s("supplementary"));section([Supplementary captions],s("supplementary-caption"));refs();return}
  title()
  section([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  s("body")
  s("tables")
  s("figures")
  appendix()
  section([Additional figure captions],s("figure-legends"))
  if named{section([Group members],s("group-members"))}
  section([Data availability],safe("data-availability"))
  section([Ethical considerations],safe("ethics-statement"))
  section([Author contributions],safe("author-contributions"))
  section([Competing interests],safe("competing-interests"))
  section([Funding],safe("funding"))
  section([AI declaration],safe("ai-declaration"))
  if named{section([Acknowledgements],s("acknowledgements"))}
  if part=="complete"{
    section([Supplementary material],s("supplementary"))
    section([Supplementary captions],s("supplementary-caption"))
    if named{section([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    section([Supplementary captions],s("supplementary-caption"))
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
  refs()
}
