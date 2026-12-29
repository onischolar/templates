#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:23pt,below:15.6pt,sticky:true)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let section(k,label)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let title()=if has(meta.title){
    block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))
  }
  let author-info()=if named{
    set par(first-line-indent:0pt)
    for a in people {
      block(strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      for v in (a.at("position",default:""),a.affiliation_list.map(x=>x.name).filter(has).dedup().join("; "),a.at("address",default:""),a.at("phone",default:""),a.at("email",default:""),a.at("orcid",default:"")) {
        if has(v){block(v)}
      }
    }
    section("correspondence",[Correspondence])
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
    section("author-contributions",[Author contributions])
    section("competing-interests",[Competing interests])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }else{s("bib_manual")}
  }
  let appendix(first-break:true)=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    show heading.where(level:1):h=>context{
      if first-break or counter(heading).get().first()>1{pagebreak(weak:true)}
      block(width:100%,above:23pt,below:15.6pt,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+"."+str(n))
      set math.equation(numbering:n=>[(#a.#n)])
      run.join()
    }}
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not nodes.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in nodes{
      if x.func()==heading and x.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      }else{run.push(x)}
    }
    part(run)
  }
  let pictures()={
    set footnote.entry(separator:none)
    show footnote.entry:f=>context{if not query(<ijmr-source-note>).any(m=>m.value==f.note.location()){f}}
    let collect(f)=context{
      let p=oni-parts(f)
      if p!=none{
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind:f.kind,n:n,caption:p.title,translated:p.translated,body:p.body,note:p.note,footnotes:p.footnotes))<ijmr-illustration>])
      }
    }
    let capture(c)=if has(c){
      show figure:collect
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t))<ijmr-illustration>])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show selector(list).or(enum).or(parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijmr-source-note>])}
      pdf.artifact(c)
    }
    capture(s("body"))
    capture(s("figures"))
    capture(s("tables"))
    context{
      let items=query(<ijmr-illustration>).map(x=>x.value)
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        if x.n==none{x.body;continue}
        let cap=[#strong(if x.kind==table{[Table #x.n.]}else{[Figure #x.n.]}) #if x.caption!=none{x.caption}]
        if x.kind==table{block(width:100%,sticky:true,below:6pt,cap)}
        x.body
        if x.kind!=table{block(width:100%,above:6pt,cap)}
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }
  if mode=="title-page"{title();author-info();return}
  if mode=="illustrations"{pictures();return}
  if mode=="supporting"{title();appendix(first-break:false);section("supplement",[Supporting information]);refs();return}
  title()
  if named{author-info()}
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  s("body")
  if has(s("figures")){s("figures");parbreak()}
  if has(s("tables")){s("tables");parbreak()}
  section("notes",[Notes])
  refs()
  if mode=="complete"{appendix();section("supplement",[Supporting information])}
  else if has(s("appendix")) or has(s("supplement")){
    block(width:100%,above:12pt,below:12pt,text(size:11pt,style:"italic")[Appendices and supporting information are submitted separately. Select Supporting information to export them.])
  }
}
