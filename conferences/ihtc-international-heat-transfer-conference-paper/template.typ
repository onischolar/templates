#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let ci=g("corresponding_author_number",d:1) - 1
  let corr=authors.at(ci,default:none)
  let edition=g("conference_edition",d:"18")
  let details=if has(g("conference_details")){g("conference_details")}else if edition=="18"{"August 2–7, 2026, Rio de Janeiro, Brazil"}else{""}
  let paper=g("paper_number")
  let ordinal(n)=n+if n.ends-with("11") or n.ends-with("12") or n.ends-with("13"){"th"}else if n.ends-with("1"){"st"}else if n.ends-with("2"){"nd"}else if n.ends-with("3"){"rd"}else{"th"}
  let paper-code=if has(paper) and paper.starts-with("IHTC"){paper}else if has(edition){[IHTC#edition#if has(paper){[-#paper]}]}else{paper}
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let head()=context{
    if here().page()==1{
      move(dy:27.7pt,grid(columns:(86pt,1fr),column-gutter:12pt,align:(left+top,right+top),
        move(dx:7.7pt,dy:4.6pt,image("ihtc-logo.jpeg",width:76pt,alt:"International Heat Transfer Conference")),
        block(width:100%,{
          set text(font:sans,size:10pt,weight:"bold")
          set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
          align(right,[Proceedings of the #if has(edition){[ #ordinal(edition) ]}International Heat Transfer Conference#if has(edition){[, IHTC-#edition]}#if has(details){linebreak();details}])
          v(13pt)
          align(right,text(size:13pt,paper-code))
        })
      ))
    }else{
      move(dy:-9.4pt,block(width:100%,align(right,text(font:sans,size:12pt,weight:"bold",paper-code))))
    }
  }
  let footer()=context{align(center,text(font:serif,size:12pt,counter(page).display()))}
  set page(paper:"a4",margin:20mm,header:head(),header-ascent:0pt,footer:footer(),footer-descent:15pt,numbering:none)
  set text(font:serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:14.3pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set heading(numbering:"1.")
  show heading.where(level:1):it=>context{
    block(width:100%,above:25pt,below:12.65pt,sticky:true,align(center,text(size:12pt,weight:"bold",[
      #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(.5em)}#upper(it.body)
    ])))
  }
  show heading.where(level:2):it=>context{
    text(size:12pt,weight:"bold",[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(.3em)}#it.body. #h(2pt)])
  }
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:3):it=>text(size:11pt,style:"italic",[#underline(it.body). #h(4pt)])
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):it=>text(size:11pt,style:"italic",it.body)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[eq.#numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show:oni-academic-defaults
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ #h(.3em)])
  show figure.caption:it=>context{
    block(width:100%,above:6pt,below:6pt,sticky:true,{
      set text(font:serif,size:11pt,weight:"regular")
      set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
      let c=[#if it.numbering!=none{[#strong([#it.supplement #it.counter.display(it.numbering)])#it.separator]}#it.body]
      layout(size=>{
        if measure(c,width:size.width).height<=13pt{align(center,c)}else{align(left,c)}
      })
    })
  }
  set figure(gap:8pt)
  set table(align:center+top,inset:4pt,stroke:(x,y)=>(
    top:if y==0{.9pt},
    bottom:if y==0{.5pt},
    left:if x>0{.4pt},
    right:none,
  ))
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  // The conference asks for a 40 mm title baseline on the first page.
  v(43pt)
  if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:14pt,weight:"bold",upper(meta.title))))}
  if named and authors.len()>0{
    {
      set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
      block(width:100%,align(center,text(size:11pt,weight:"bold",authors.enumerate().map(((i,a))=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
        #if i==ci{super("*")}
      ]).join(", "))))
      if all-units.len()>0{v(11pt)}
      for (i,u) in all-units.enumerate(){block(width:100%,align(center,[#super(str(i+1))#u]))}
    }
  }
  if corr!=none and has(corr.at("email",default:"")){
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],[#text(size:10.5pt,[\*Corresponding Author: #corr.at("email",default:"")])]))
    counter(footnote).update(0)
  }
  let abstract-figures=state("ihtc-abstract-figures",())
  if has(s("abstract")){
    block(width:100%,above:12pt,below:11pt,sticky:true,align(center,text(size:12pt,weight:"bold",[ABSTRACT])))
    show figure:it=>{
      let p=oni-parts(it)
      if p==none{it}else{
        abstract-figures.update(a=>a+(p,))
        text(style:"italic",[(This #if it.kind==table{[table]}else{[figure]} is placed after the keywords.)])
      }
    }
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:11pt,below:12pt,text(size:10pt,[*KEYWORDS:* #meta.keywords_list.join(", ")]))}
  context{for p in abstract-figures.get(){align(center,oni-figure-layout(p))}}
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  if has(s("body")){oni-run-in-headings(s("body"),levels:(2,3))}
  s("tables");s("figures")
  if has(s("conclusion")){heading(level:1)[Conclusions];s("conclusion")}
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):set heading(numbering:n=>letter)
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("nomenclature")){
    heading(level:1,numbering:none)[Nomenclature]
    columns(2,gutter:12pt,s("nomenclature"))
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:20pt)}else{s("bib_manual")}
  }
}
