#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=g("document_part",d:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contact=marked.first(default:fallback)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,top:47mm,bottom:48mm),header-ascent:9mm,header:context{
    let n=counter(page).get().first()
    let run=if named and has(g("running_authors")){g("running_authors")}else if named and authors.len()>0{authors.first().name}
    let label=if n==1{[Commun. Math. Res.]}else{[#if has(run){[#run / ]}Commun. Math. Res.]}
    pdf.artifact(grid(columns:(1fr,auto),gutter:8pt,
      text(size:10pt,label),
      if n>1{text(size:10pt,str(n))}else{[]}))
  })
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,leading:3pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set block(above:17pt,below:9pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:4):set text(size:12pt)
  show heading.where(numbering:none):set text(size:12pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n))
  let environments=("theorem","lemma","proposition","corollary","definition","example","remark")
  show selector(figure.where(kind:"theorem")).or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark")):set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),n))
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      counter(math.equation).update(0)
      for k in environments{counter(figure.where(kind:k)).update(0)}
    }
    h
  }
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let section(label,v)=if has(v){heading(numbering:none,outlined:false,label);v;parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,sticky:orgs.len()>0,below:7pt,text(size:14pt,authors.map(a=>[
        #a.name#if orgs.len()>1{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a==contact{footnote(numbering:n=>"*",[Corresponding author. #if has(a.at("email",default:"")){[ #emph[Email address:] #a.email]} ])}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,style:"italic",[#if orgs.len()>1{super(str(i+1));h(3pt)}#u]))}
      for a in authors{
        let details=("department","location","address","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a!=contact and has(a.at("email",default:"")){details.push(a.email)}
        if details.len()>0{block(width:100%,text(size:11pt,style:"italic",[#a.name: #details.join("; ")]))}
      }
    }
  }
  let abstract()=if has(s("abstract")) or has(g("msc")) or meta.keywords_list.len()>0{
    v(15pt)
    line(length:100%,stroke:.8pt)
    v(9pt)
    set par(first-line-indent:0pt)
    if has(s("abstract")){block(width:100%,inset:(left:17mm),text(size:11pt,[#strong[Abstract.] #s("abstract")]))}
    if has(g("msc")){block(width:100%,above:9pt,text(size:11pt,[#strong[AMS subject classifications:] #g("msc")]))}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,text(size:11pt,[#strong[Key words:] #meta.keywords_list.join(", ")]))}
    v(9pt);line(length:100%,stroke:.8pt);v(12pt)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:1pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let ns=a.at("children",default:(a,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:16pt,below:9pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#letter.#n)])
        if cuts.len()==0{heading(level:1)[Appendix]}
        ns.slice(start,cuts.at(i+1,default:ns.len())).join()
      }
    }
  }
  if mode=="cover"{
    title()
    if named{section([Cover letter],s("cover-letter"))}
    return
  }
  if mode=="supplement"{
    title()
    section([Supplementary material],s("supplementary"))
    refs()
    return
  }
  v(22mm)
  title()
  abstract()
  counter(footnote).update(0)
  s("body")
  s("figures");s("tables");appendix()
  section([Data availability],safe("data-availability"))
  section([Conflict of interest],safe("competing-interests"))
  section([AI use declaration],safe("ai-declaration"))
  if named and has(s("author-contributions")){section([Author contributions],s("author-contributions"))}
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,outlined:false)[Acknowledgments]
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("funding")){s("funding")}
  }
  refs()
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);section([Supplementary material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);section([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
