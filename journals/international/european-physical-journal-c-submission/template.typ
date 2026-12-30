#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let names=authors.map(a=>a.name)
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let font=("Latin Modern Roman",)+latin-serif
  let rw=174mm
  let unit(a)=a.affiliation_list.map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.name}).filter(x=>x!="")
  let units=authors.map(unit).flatten().dedup()
  let sec(t,c)={heading(t,numbering:none);c}
  let run(t,c)={block(above:5pt,below:3pt,[#strong(t) #c])}
  set document(title:meta.title,author:names,keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:14.85mm,right:21.17mm,top:32mm,bottom:32mm),foreground:context{
    let pg=counter(page).get().first()
    place(top+left,dx:14.85mm,dy:17.9mm,pdf.artifact({
      set text(font:font,size:10pt)
      set par(first-line-indent:0pt,leading:0.7pt)
      if pg==1{
        block(width:rw,height:9.3mm,stroke:.4pt,inset:3pt,[*Eur. Phys. J. C manuscript No.* #linebreak() (will be inserted by the editor)])
        v(1.1mm)
        line(length:rw,stroke:.4pt)
        v(3.4mm)
        line(length:rw,stroke:1pt)
      }else{
        v(5.8mm)
        text(size:8.5pt,counter(page).display())
        v(1.3mm)
        line(length:rw,stroke:.4pt)
      }
    }))
  })
  set text(font:font,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:2.45pt,spacing:3pt,first-line-indent:(amount:1em,all:false))
  set heading(numbering:"1.1")
  show heading:set block(above:14pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(size:10pt,weight:"regular")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set align(left)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption:it=>context{
    block(width:100%,sticky:it.position==top,[#if it.numbering!=none{strong[#it.supplement #it.counter.display(it.numbering)];h(.45em)}#it.body])
  }
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:4pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote.entry(separator:line(length:33%,stroke:.4pt),clearance:8pt,gap:4pt)
  show footnote.entry:it=>context {
    if not query(<epjc-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("epjc-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("epjc-table-note").step()
          context{
            let mark=numbering("a",counter("epjc-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<epjc-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<epjc-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt);oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  let refs()={
    if has(s("bibliography")){sec([References],render-bib(slots.bibliography,size:9pt,leading:2.5pt,entry-spacing:2pt))}
    else if has(s("bib_manual")){sec([References],slots.bib_manual)}
  }
  if mode in ("supplement","supplement-descriptions"){
    set page(margin:1in,header:none,foreground:none)
    sec(if mode=="supplement"{[Electronic supplementary material]}else{[Supplementary file captions]},none)
    if meta.title!=""{block(strong(meta.title))}
    if mode=="supplement"{if has(s("supplementary")){s("supplementary")};refs()}
    else if has(s("supplementary-material-description")){s("supplementary-material-description")}
    return
  }
  let masthead={
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:2pt)
    v(43pt)
    block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))
    if has(g("subtitle")){block(text(size:12pt,weight:"bold",g("subtitle")))}
    if authors.len()>0{
      v(17pt)
      let by=authors.map(a=>{
        let marks=unit(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
        [#a.name#if marks!=""{super(marks)}]
      }).join(", ")
      block(width:100%,sticky:true,text(size:10pt,weight:"bold",by))
      v(6pt)
      for (i,u) in units.enumerate(){block(text(size:9pt,[#super(str(i+1))#u]))}
      for a in authors {
        if a.at("email",default:"") not in (none,""){
          block(text(size:9pt,[#a.name: #link("mailto:"+a.email,a.email)]))
        }
        for (k,title) in (("present_address","Present address"),("note","Author note")){
          if has(a.at(k,default:"")){block(text(size:9pt,[#a.name — #title: #a.at(k)]))}
        }
        if has(a.at("orcid",default:"")){block(text(size:9pt,[#a.name: ORCID #a.orcid]))}
      }
      for k in ("title-note","author-note","present-address"){if has(s(k)){block(text(size:9pt,s(k)))}}
    }
    v(22pt)
  }
  masthead
  columns(2,gutter:6mm,{
    if has(s("abstract")){block(above:0pt,[#strong[Abstract] #s("abstract")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords] #meta.keywords_list.join(" · ")])}
    for (k,label) in (("pacs_codes","PACS"),("msc_codes","MSC")){
      let fallback=meta.at("classification_codes",default:(:)).at(label,default:"")
      let val=if has(g(k)){g(k)}else{fallback}
      if has(val){block([#strong(label) #val])}
    }
    slots.body
    if named and has(s("acknowledgements")){run([Acknowledgements],s("acknowledgements"))}
    if named and has(s("funding")){run([Funding],s("funding"))}
    if named and has(s("competing-interests")){run([Competing Interests],s("competing-interests"))}
    let data=if named{s("data-availability")}else{s("data-availability-blind")}
    let code=if named{s("code-availability")}else{s("code-availability-blind")}
    run([Data Availability Statement],if has(data){data}else{[]})
    run([Code Availability Statement],if has(code){code}else{[]})
    if named and has(s("credit")){run([Author Contributions],s("credit"))}
    let ai=if named{s("ai-declaration")}else{s("ai-declaration-blind")}
    if has(ai){run([AI use disclosure],ai)}
    if has(s("appendix")){
      let d=s("appendix")
      let parts=if d.func()==[].func(){d.children}else{(d,)}
      let k=0
      counter(heading).update(0)
      set heading(numbering:(..args)=>{let n=args.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      for p in parts{
        if p.func()==heading and p.depth==1{k+=1;counter(math.equation).update(0);p}
        else{let a=calc.max(k,1);set math.equation(numbering:i=>[(#numbering("A1",a,i))]);p}
      }
    }
    refs()
    if mode=="main"{
      if has(s("supplementary")){block(emph[Electronic supplementary material is supplied separately.])}
      if has(s("supplementary-material-description")){block(emph[Supplementary file captions are supplied separately.])}
    }
  })
  if mode=="complete"{
    for (key,lab) in (("supplementary","Electronic supplementary material"),("supplementary-material-description","Supplementary file captions")){
      if has(s(key)){pagebreak(weak:true);sec(lab,s(key))}
    }
  }
}
