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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,first-line-indent:.5in,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:(..nums)=>numbering(if nums.pos().len()==1{"1."}else{"1.1"},..nums.pos()))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",size:12pt,style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set align(center)
  set table(align:center,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  let notes=counter("ie-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    notes.step()
    context{
      let n=notes.get().first()
      [#metadata((index:n,body:f.body))<ie-endnote>#super(str(n))]
    }
  }
  let endnotes()=context{
    let items=query(<ie-endnote>).map(x=>x.value)
    if items.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in items{block(width:100%,[#super(str(n.index)) #n.body])}
      s("notes")
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let titlepart(details:true)={
    block(width:100%,sticky:true,below:20pt,{set par(justify:false,first-line-indent:0pt,leading:10.15pt,spacing:10.15pt);align(center,text(size:14pt,weight:"bold",meta.title))})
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
      if has(g("postal_address")){block([Postal address: #g("postal_address")])}
      if has(g("word_count")){block([Word count: #g("word_count")])}
      if has(s("correspondence")){block(width:100%,s("correspondence"))}
      if has(s("author-note")){block(width:100%,s("author-note"))}
      if has(s("author-contributions")){section([Author contributions],s("author-contributions"))}
      if has(s("acknowledgements")){section([Acknowledgements],s("acknowledgements"))}
      if has(s("funding")){section([Funding],s("funding"))}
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

  let deferred(k,images:true)=context{
    let items=query(<journal-deferred>).map(m=>m.value).filter(m=>m.kind==k)
    for (i,x) in items.enumerate(){
      if i>0 or main{pagebreak(weak:true)}
      if x.n==none{x.body;continue}
      let cap=[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]
      if k==table{
        block(width:100%,below:6pt,sticky:true,align(center,text(size:12pt,cap)))
        x.body
      }else{
        if images{align(center,x.body)}
        block(width:100%,above:6pt,align(center,text(size:12pt,cap)))
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let tail()={

    section([Competing interests],branch("competing-interests"))
    section([Ethics approval],branch("ethics-statement"))
    section([Data availability],branch("data-availability"))
  }
  let abstractpart()={
    if has(s("abstract")){block(width:100%,inset:(left:.4in,right:.4in),above:12pt,below:12pt,emph([#strong[Abstract:] #s("abstract")]))}
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("jel")){block(width:100%,below:12pt,[#strong[JEL Classification:] #g("jel")])}
  }
  if mode=="title-page"{
    titlepart()

  }else{
    titlepart(details:named)
    abstractpart()
    if complete{
      s("body");s("tables");s("figures");tail();appendices();endnotes();refs()
    }else{
      {
        show figure:f=>record(f)
        show table:t=>record-table(t)
        s("body");s("tables");s("figures");tail();appendices()
      }
      endnotes()
      refs()
      deferred(table)
      deferred(image)
    }
  }
}
