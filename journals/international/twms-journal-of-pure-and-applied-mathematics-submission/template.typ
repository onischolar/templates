#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let short=if has(g("running_title")){g("running_title")}else if has(meta.title) and meta.title.len()<=75{meta.title}else{""}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,header:context{
    let p=here().page()
    if p>1{
      set text(size:8pt)
      grid(columns:(1fr,8fr,1fr),align:(left,center,right),if calc.even(p){str(p)}else{[]},align(center,upper(if named and people.len()>0{people.first().name+if has(short){": "+short}else{""}}else{short})),if calc.odd(p){str(p)}else{[]})
    }
  },footer:context{if here().page()==1{align(center,text(size:8pt,str(here().page())))}})
  set text(font:("Latin Modern Roman","New Computer Modern")+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:12pt,leading:3.25pt,spacing:3.25pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"regular")
  show heading:set block(above:17pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  set table(inset:3pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show:oni-figures
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
  let title()={
    set par(justify:false,first-line-indent:0pt)
    block(width:100%,below:35pt,text(size:8pt,[TWMS J. Pure Appl. Math.]))
    if has(meta.title){block(width:100%,below:18pt,sticky:true,align(center,text(size:11pt,weight:"bold",upper(meta.title))))}
    if named and people.len()>0{
      block(width:100%,below:14pt,align(center,text(size:9pt,people.map(a=>{
        let details=units(a).map(x=>[ #x])
        for k in ("address","present_address","email","orcid","note"){
          if has(a.at(k,default:"")){details.push([#if k=="present_address"{[Present address: ]}#if k=="email"{[e-mail: ]}#a.at(k)])}
        }
        [#upper(a.name)#if details.len()>0{footnote(details.join([; ]))}]
      }).join(", "))))
    }
    if named and has(s("author-details")){footnote(s("author-details"))}
  }
  let abstract()={
    if has(s("abstract")) or meta.keywords_list.len()>0 or has(g("msc")){
      block(width:100%,inset:(x:35.8pt),below:14pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:8pt,justify:true)
        if has(s("abstract")){[#smallcaps[Abstract.] #s("abstract")];parbreak()}
        if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join(", ")];parbreak()}
        if has(g("msc")){[AMS Subject Classification: #g("msc")]}
      })
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:0pt,hanging-indent:20pt)}else{s("bib_manual")}
  }
  let elems(x)=x.fields().at("children",default:(x,))
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:if appendix{n=>[(#num(n))]}else{"(1)"})
    show figure.where(kind:"theorem"):set figure(numbering:num)
    show figure.where(kind:"lemma"):set figure(numbering:num)
    show figure.where(kind:"proposition"):set figure(numbering:num)
    show figure.where(kind:"corollary"):set figure(numbering:num)
    show figure.where(kind:"definition"):set figure(numbering:num)
    show figure.where(kind:"algorithm"):set figure(numbering:num)
    set figure(numbering:num) if appendix
    oni-run-in-headings(run.join(),levels:range(3,11))
  }
  let body(content,appendix:false)=context{
    let ch=counter(heading).get().first()
    let run=()
    for item in elems(content){
      if item.func()==heading and item.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        run=()
        ch+=1
        for kind in ("theorem","lemma","proposition","corollary","definition","algorithm"){counter(figure.where(kind:kind)).update(0)}
        if appendix{for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}}
      }
      run.push(item)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  title()
  abstract()
  if has(s("body")){body(s("body"))}
  s("figures")
  s("tables")
  if named and has(s("acknowledgements")){heading(level:1)[Acknowledgement];s("acknowledgements")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(width:100%,above:17pt,below:7pt,sticky:true,align(center,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
    let ap=s("appendix")
    body(if elems(ap).any(x=>x.func()==heading and x.at("depth",default:1)==1){ap}else{heading(depth:1)[Appendix]+ap},appendix:true)
  }
  bib()
  if has(s("supplementary")){heading(numbering:none)[Supplementary material];s("supplementary")}
  if named and has(s("biography")){heading(numbering:none)[Author biographies];text(size:9pt,s("biography"))}
}
