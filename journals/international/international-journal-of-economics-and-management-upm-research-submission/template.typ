#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"main")
  let main=mode=="main"
  let complete=mode=="complete"
  let branch(k)=if named{s(k)}else{s(k+"-blind")}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:(left:4cm,right:2.54cm,top:2.54cm,bottom:2.54cm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,{set par(justify:false,first-line-indent:0pt);align(center,upper(h.body))})
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set align(center)
  set table(align:center,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:true,leading:13pt,spacing:13pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let titlepart(details:true)={
    block(width:100%,sticky:true,below:20pt,{set par(justify:false,first-line-indent:0pt,leading:18.2pt,spacing:18.2pt);align(center,text(size:14pt,weight:"bold",upper(meta.title)))})
    if named and details{
      block(width:100%,below:12pt,{
        set par(first-line-indent:0pt,justify:false)
        align(center,authors.map(a=>[
          #a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
          #if a in primary{super[\*]}
        ]).join([, ]))
      })
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in primary{
        if has(a.at("email",default:"")){block(width:100%,[Correspondence: #a.name, #link("mailto:"+a.email,a.email)])}
      }
      if has(g("phone")){block([Telephone: #g("phone")])};if has(g("fax")){block([Fax: #g("fax")])}
      if has(s("correspondence")){block(width:100%,s("correspondence"))}
      if has(s("author-note")){block(width:100%,s("author-note"))}
    }
    
  }
  let app=heading.where(level:1,supplement:[Appendix])
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:24pt,below:12pt,context strong([Appendix #counter(heading).display("A") #h.body]))
    }
    s("appendix")
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,fnum(f))
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<journal-deferred>])
    if main {block(width:100%,above:6pt,below:6pt,text(style:"italic",[Insert #f.supplement #n here.]))}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,body:t,n:none))<journal-deferred>])
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let deferred(k,images:true)=context{
    let items=query(<journal-deferred>).map(m=>m.value).filter(m=>m.kind==k)
    for (i,x) in items.enumerate(){
      if i>0 or main{pagebreak(weak:true)}
      if x.n==none{x.body;continue}
      let cap=[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]
      if k==table{
        block(width:100%,below:6pt,sticky:true,align(center,text(size:10pt,cap)))
        x.body
      }else{
        if true{block(width:100%,below:6pt,sticky:true,align(center,text(size:10pt,cap)))}
        if images{align(center,x.body)}
        if not true{block(width:100%,above:6pt,align(center,text(size:10pt,cap)))}
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:13.8pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let tail()={
    if named{section([Acknowledgements],s("acknowledgements"));section([Funding],s("funding"))}
    section([Competing interests],branch("competing-interests"))
    section([Ethics approval],branch("ethics-statement"))
    section([Data availability],branch("data-availability"))
  }
  if mode=="title-page"{titlepart()}
  else{
    titlepart(details:named)
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,below:14pt,[#strong[Keywords:] #meta.keywords_list.sorted().join(", ")])}
    
    if complete{s("body");s("tables");s("figures");tail();appendices();refs()}
    else{
      {
        show figure:f=>record(f)
        show table:t=>record-table(t)
        s("body")
        s("tables")
        s("figures")
        tail()
        appendices()
      }
      refs()
      deferred(table)
      deferred(image)
    }
  }
}
