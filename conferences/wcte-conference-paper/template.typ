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
  let mode=g("document_part",d:"full")
  let ext=mode=="extended"
  let complete=mode=="complete"
  let year=g("conference_year",d:"2027")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:26mm,bottom:18mm,x:20mm),columns:if ext{1}else{2},header:none,footer:none,numbering:none)
  set columns(gutter:10mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:not ext,first-line-indent:0pt,leading:1.5pt,spacing:7.5pt)
  set heading(numbering:"1.1.1")
  show heading:it=>context{
    block(width:100%,above:10pt,below:6pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      set text(size:if it.level==1{12pt}else if it.level==2{11pt}else{10pt},weight:"bold")
      let label=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))+" "}else{""}
      [#label#if it.level==1 or (it.level==2 and not ext){upper(it.body)}else{it.body}]
    })
  }
  show heading.where(level:1):set heading(numbering:"1.")
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:3pt,below:3pt)
  show figure.caption:set align(center)
  set figure(gap:5pt)
  set table(align:center+top,inset:3pt,stroke:.5pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:8pt)
  let unsupported(what)=[#h(2pt)#text(style:"italic",[(WCTE does not accept #what in the abstract. Choose Export file → Complete manuscript to review this material.)])#h(2pt)]
  let front-notes=state("wcte-front-notes",())
  let float-note(it)=context{
    front-notes.update(n=>n+(it.body,))
    super(str(counter(footnote).at(it.location()).first()))
  }
  let after-float()=context{
    let n=front-notes.get()
    if n.len()>0{counter(footnote).update(0)}
    for note in n{show footnote:it=>[];block(height:0pt,footnote(note))}
  }
  let front(float:false)={
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if year=="2027"{align(right,image("wcte-logo.png",width:147pt,alt:"World Conference on Timber Engineering 2027"))}
    else if has(year){block(width:100%,height:54pt,align(right+horizon,text(size:14pt,weight:"bold",[WCTE #year])))}
    v(if ext{5pt}else{19pt})
    if has(meta.title){block(width:100%,below:if ext{15pt}else{16pt},sticky:true,align(center,text(size:14pt,weight:"bold",upper(meta.title))))}
    if named and authors.len()>0{
      block(width:100%,align(center,text(size:12pt,authors.enumerate().map(((i,a))=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}
        #if corr!=none and i==ci{super("*")}
      ]).join(", "))))
      if all-units.len()>0{v(7pt)}
      for (i,u) in all-units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      if corr!=none and (has(corr.at("email",default:"")) or has(g("corresponding_address"))){
        block(width:100%,align(center,emph([
          \*Corresponding author: #if has(g("corresponding_address")){g("corresponding_address")}
          #if has(corr.at("email",default:"")){corr.at("email",default:"")}
        ])))
      }
    }
    if has(s("abstract")){
      block(width:100%,above:if ext{23pt}else{47pt},below:6pt,{
        set par(justify:not ext,first-line-indent:0pt,leading:1.5pt,spacing:3pt)
        if complete{
          if float{show footnote:it=>float-note(it);[*ABSTRACT:* #s("abstract")]}else{[*ABSTRACT:* #s("abstract")]}
        }else{
          show ref:it=>unsupported("references")
          show math.equation:it=>context{
            if it.block and it.numbering!=none{counter(math.equation).update(n=>calc.max(0,n - 1))}
            unsupported("mathematical expressions")
          }
          show footnote:it=>context{
            counter(footnote).update(n=>calc.max(0,n - 1))
            unsupported("footnotes")
          }
          show figure:it=>context{
            counter(figure.where(kind:it.kind)).update(n=>calc.max(0,n - 1))
            unsupported(if it.kind==table{"tables"}else{"figures"})
          }
          [*ABSTRACT:* #s("abstract")]
        }
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:6pt,[*KEYWORDS:* #meta.keywords_list.join(", ")])}
    if has(g("research_theme")){block(width:100%,above:3pt,below:3pt,[*THEME:* #g("research_theme")])}
  }
  if ext{front()}
  else{
    context{
      if oni-exceeds-page(front(),columns:1,share:.6){page(columns:1,front())}
      else{place(top,scope:"parent",float:true,clearance:9pt,front(float:true));after-float()}
    }
  }
  let sec(k,l)=if has(s(k)){heading(l);s(k)}
  s("body");s("tables");s("figures")
  sec("conclusion",[Conclusions])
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
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:8pt,below:3pt,sticky:true,{
          set par(justify:false,first-line-indent:0pt)
          text(size:12pt,weight:"bold",[Appendix #letter. #it.body])
        })
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:3pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
}
