#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],())
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=get("document_part",d:"main")
  let title=meta.title
  let short=get("running_title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3.5cm,numbering:"1",number-align:bottom+right,
    header:context if counter(page).get().first()>0{
      set text(font:latin-serif,size:10pt)
      let name=if not named{""}else if has(get("running_author")){get("running_author")}else if authors.len()>0{authors.first().name}else{""}
      if has(name){name}
      if has(short){h(1fr);short}
    })
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,strong(upper(h.body)))
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:5):set text(size:12pt,style:"italic",weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:8pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:14pt,below:14pt)
  show figure:set par.line(numbering:none)
  set table(inset:4pt,align:left+top,stroke:(_,y)=>if y==0{(top:.5pt,bottom:.3pt)}else{none})
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.5pt),t))
  show table:set text(font:("Arial",)+latin-sans,size:10pt,weight:"regular",style:"normal")
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let note-counter=counter("geo-table-note")
  show footnote.entry:e=>context{if not query(<geo-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<geo-source-note>).any(m=>m.value==e.note.location()){e}}
  let table-body(b)=context{
    let owner=here()
    note-counter.update(0)
    {
      show footnote:f=>{
        note-counter.step()
        context{
          let mark=numbering("a",note-counter.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<geo-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<geo-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,text(size:10pt,[#super(m.value.mark) #m.value.body]))
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{p.captions}
      if p.note!=none{block(p.note)}
    }else{oni-figure-layout(p)}
  })
  let front()={
    if has(title){block(width:100%,below:12pt,sticky:true,text(weight:"bold",title))}
    if has(short){block(width:100%,[Short title: #short])}
    if named{
      let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
      let units=authors.map(aff).flatten().dedup()
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      let contacts=if selected.len()>0{(selected.first(),)}else if fallback!=none{(fallback,)}else{()}
      block(width:100%,authors.map(a=>{
        let ids=aff(a).map(u=>str(units.position(v=>v==u)+1))
        [#a.name#if ids.len()>0{super(ids.join(","))}#if a in contacts{super("*")}]
      }).join([, ]))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        let info=("department","location","address","present_address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if info.len()>0 or a in contacts{block(width:100%,[#a.name#if a in contacts{[ (Corresponding author)]}#if info.len()>0{[: #info.join("; ")]}])}
      }
      section("Contact details","contact-details")
    }
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let bibliography-block()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    let total=calc.max(1,cuts.len())
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    {
      set figure(numbering:"I")
      set heading(supplement:[Appendix],numbering:if total>1{"I.1"}else{none})
      for i in range(total){
        let mark=numbering("I",i+1)
        {
          show heading.where(level:1):h=>block(width:100%,above:24pt,below:12pt,sticky:true,
            strong([APPENDIX#if total>1{[ #mark.] }else{[. ]}#upper(h.body)]))
          if cuts.len()==0{heading[Additional material]}
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
  }
  let capture(b,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<geo-art>])
      if not source-only and n!=none{[Figure #n follows the references.]}
    }
    if source-only{
      show selector(table).or(figure.where(kind:table)).or(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<geo-source-note>])}
      pdf.artifact(b)
    }else{b}
  }
  let artwork(legends-only:false)=context{
    let rows=query(<geo-art>).map(m=>m.value)
    if rows.len()>0 or has(s("figure-legends")){
      heading(numbering:none)[Figure captions]
      for x in rows{
        if x.n!=none or x.title!=none{block(width:100%,[#strong[Figure#if x.n!=none{[ #x.n]}.] #if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
      s("figure-legends")
      if not legends-only{
        for x in rows{
          pagebreak(weak:true)
          if x.n!=none{block([Figure #x.n])}
          align(center,x.body)
        }
      }
    }
  }
  let main-text()={s("body");s("tables");s("figures")}
  if mode=="legends"{capture({main-text();appendix()},source-only:true);artwork(legends-only:true);return}
  if mode=="appendix"{appendix();s("supplement");return}
  front()
  capture(main-text())
  if named{section("Acknowledgements","acknowledgements")}
  bibliography-block()
  if get("appendix_online",d:false) and mode=="main" and (has(s("appendix")) or has(s("supplement"))){
    block([Appendices are supplied in a separate electronic file.])
  }else{capture(appendix());section("Supplementary material","supplement")}
  artwork()
}
