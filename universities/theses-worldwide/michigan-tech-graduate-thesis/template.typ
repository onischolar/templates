#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let slot(k)=slots.at(k,default:[])
  let present(x)=x not in (none,"",[])
  let blind=get("is_blind",d:false)
  let author-names=if blind{()}else{get("authors",d:()).map(a=>a.name).filter(n=>n not in (none,""))}
  let name=if author-names.len()==0{""}else{author-names.join(", ")}
  let phd=get("degree_type",d:"doctoral")=="doctoral"
  let kind=if phd{"dissertation"}else{"thesis"}
  let degree=upper(if phd{"Doctor of Philosophy"}else{get("masters_degree",d:"Master of Science")})
  let program=get("program")
  let college=get("academic_unit_type",d:"department")=="college"
  let academic-unit=get("academic_unit")
  let term-year=str(get("year"))
  let paper-title=get("title")
  let mode=get("line_spacing",d:"single")
  let scale=if mode=="double"{2}else if mode=="one_half"{1.5}else{1}
  let cadence=13.8pt*scale
  let lead=cadence - 12pt
  let paragraph-gap=lead+12pt*scale
  let w=432pt
  let chapter=state("mtu-chapter","1")
  let same-page=state("mtu-folio","i")
  let appendix=counter("mtu-appendix")
  let next()=pagebreak(weak:true)
  let one(c)={
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    c
  }
  let cell-line(c)=block(width:100%,above:0pt,below:0pt,one(c))
  let centered(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
  let support-row(c)=block(width:100%,above:0pt,below:0pt,one(c))
  let cover-gap(y)=v(y,weak:false)
  let format-section(kind,n)=[#kind.#n]
  let fig-number(f,loc)=format-section(chapter.at(loc),f.caption.counter.at(loc).first())
  set document(title:paper-title,author:if name==""{()}else{(name,)})
  set text(font:latin-serif+zh-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:12pt,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:90pt),header:none,footer:none)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:paragraph-gap)
  show link:set text(fill:black)
  show footnote.entry: it=>one(text(size:10pt,it))
  show quote.where(block:true): it=>block(inset:(left:36pt),one(it.body))
  let heading-size(level)=if level<=2{16pt}else if level==3{14pt}else{12pt}
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:lead)
  show heading.where(level:1):set text(font:latin-sans,size:16pt,weight:"bold",top-edge:16pt)
  show heading.where(level:2):set text(font:latin-sans,size:16pt,weight:"bold",top-edge:16pt)
  show heading.where(level:3):set text(font:latin-sans,size:14pt,weight:"bold",top-edge:14pt)
  show heading.where(level:4):set text(font:latin-sans,size:12pt,weight:"regular",style:"italic",top-edge:12pt)
  show heading.where(level:1):set block(above:0pt,below:lead+6.9pt,sticky:true)
  show heading.where(level:2):set block(above:cadence - heading-size(2)+6.9pt,below:lead+6.9pt,sticky:true)
  show heading.where(level:3):set block(above:cadence - heading-size(3)+6.9pt,below:lead+6.9pt,sticky:true)
  show heading.where(level:4):set block(above:cadence - heading-size(4)+6.9pt,below:lead+6.9pt,sticky:true)
  let heading-page(title,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,title)
  let part(title,body)={next();heading-page(title);body}
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  set figure(numbering:n=>format-section(chapter.get(),n),gap:9pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:cadence,below:cadence)
  show figure.caption:it=>block(width:100%,above:0pt,below:0pt,sticky:it.kind==table,align(left,one(it)))
  set table(align:left+top,inset:(x:5pt,y:3pt),stroke:(_,y)=>if y in (0,1){(top:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
  show figure.where(kind:table):f=>context{
    let tbl=f.body.fields().at("children",default:(f.body,)).first()
    let head=tbl.fields().at("children",default:()).first(default:none)
    let frame=measure(f.body,width:w)
    let needed=frame.height+(if f.caption==none{0pt}else{measure(one(f.caption.body),width:w).height+9pt})
    set block(breakable:needed>635pt)
    if f.caption==none or head==none or head.func()!=table.header{f}
    else{
      let n=tbl.columns.len()
      let equal=tbl.columns.all(x=>x==auto)
      let width=if equal{w}else{frame.width}
      set table(stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
      show table.cell:cell=>context{
        let continues=cell.y==0 and here().page()>f.location().page()
        let caption=if continues{
          block(width:width,above:0pt,below:0pt,align(left,one([#f.supplement #fig-number(f,f.location()). #f.caption.body (continued)])))
        }else{[]}
        let skip=if continues{measure(caption,width:width).height+9pt}else{0pt}
        block(width:if equal{width*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if continues{place(top+left,dx:0pt,pdf.artifact(caption))}
            place(top+left,dx:0pt,dy:skip - 3pt,pdf.artifact(line(length:width,stroke:.5pt)))
          }
          if continues{v(skip,weak:false)}
          one(cell)
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#format-section(chapter.get(),n))],supplement:[Equation])
  show ref:r=>{
    let e=r.element
    if e!=none and e.func()==figure and e.caption!=none and r.form=="normal"{
      let loc=e.location()
      let label=if r.supplement==none{[]}else if r.supplement==auto{[#e.supplement#sym.space.nobreak]}else{[#r.supplement#sym.space.nobreak]}
      link(loc,[#label#fig-number(e,loc)])
    }else if e!=none and e.func()==math.equation and e.block and r.form=="normal"{
      let loc=e.location()
      let label=if r.supplement==none{[]}else if r.supplement==auto{[Equation#sym.space.nobreak]}else{[#r.supplement#sym.space.nobreak]}
      link(loc,[#label;(#format-section(chapter.at(loc),counter(math.equation).at(loc).first()))])
    }else{r}
  }
  // Clean appendix-A model; omit the Word instruction boxes.
  cover-gap(if phd{56pt}else{72pt})
  centered(upper(paper-title))
  cover-gap(56pt)
  centered([By])
  cover-gap(15.6pt)
  centered(if present(name){name}else{box(height:12pt)})
  cover-gap(72pt)
  centered([A #upper(kind)])
  cover-gap(15.6pt)
  centered([Submitted in partial fulfillment of the requirements for the degree of])
  cover-gap(15.6pt)
  centered(degree)
  if present(program){cover-gap(15.6pt);centered([In #program])}
  cover-gap(72pt)
  centered([MICHIGAN TECHNOLOGICAL UNIVERSITY])
  if present(term-year){cover-gap(15.6pt);centered(term-year)}
  let owner=if blind{""}else{get("copyright_holder",d:name)}
  if present(owner){cover-gap(72pt);centered([© #term-year #owner])}
  next()
  support-row([This #kind has been approved in partial fulfillment of the requirements for the Degree of #degree#if present(program){[ in #program]}.])
  if present(academic-unit){
    cover-gap(22pt)
    block(width:100%,above:0pt,below:0pt,align(right,one([#(if college{"College of"}else{"Department of"}) #academic-unit])))
  }
  if not blind{
    let advisor=get("advisor")
    let co=get("coadvisor")
    let people=get("committee").split("\n").filter(p=>present(p))
    let head=get("unit_head")
    let label=if phd{"Dissertation"}else{"Thesis"}
    let aliases=if present(co){((label+" Co-Advisor:",advisor),(label+" Co-Advisor:",co))}else{((label+" Advisor:",advisor),)}
    let rows=(aliases+people.map(p=>("Committee Member:",p))+((if college{"College Dean:"}else{"Department Chair:"},head),)).filter(((_,person))=>present(person))
    if rows.len()>0{
      cover-gap(25pt)
      grid(columns:(2.45in,1fr),column-gutter:9pt,row-gutter:39pt,
        ..rows.map(((role,person))=>(align(right,cell-line(role)),align(left,cell-line(emph(person))))).flatten())
    }
  }
  if not blind and present(slot("dedication")){
    next()
    cover-gap(150pt)
    centered(slot("dedication"))
  }
  next()
  let folio=context {
    let p=counter(page).get().first()
    place(top+left,dx:108pt,dy:708pt,pdf.artifact(block(width:w,above:0pt,below:0pt,align(center,text(size:12pt,top-edge:12pt,numbering(same-page.get(),p))))))
  }
  set page(numbering:"i",foreground:folio)
  heading-page([Table of Contents],listed:false)
  let outlines(sel,kind:none)={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show outline.entry:it=>{
      let loc=it.element.location()
      let page-text=numbering(same-page.at(loc),counter(page).at(loc).first())
      let entry=if kind==none{it.prefix()}else{[#it.element.supplement #fig-number(it.element,loc).]}
      block(width:100%,above:0pt,below:12pt,link(loc,it.indented(entry,[
        #it.body() #box(width:1fr,repeat([.],gap:2pt)) #page-text
      ])))
    }
    outline(title:none,target:sel,depth:if kind==none{2}else{none},indent:18pt)
  }
  outlines(heading)
  context{
    if get("show_lists",d:true){
      for (k,t) in ((image,[List of Figures]),(table,[List of Tables])){
        let sel=figure.where(kind:k)
        if query(sel).any(f=>f.outlined and f.caption!=none){part(t,outlines(sel,kind:k))}
      }
    }
  }
  for (k,t) in (("author-contribution",[Author Contribution Statement]),("acknowledgements",[Acknowledgements]),("definitions",[Definitions]),("abbreviations",[List of Abbreviations])){
    if (not blind or k in ("definitions","abbreviations")) and present(slot(k)){part(t,slot(k))}
  }
  part([Abstract],slot("abstract"))
  next()
  set page(numbering:"1")
  same-page.update("1")
  counter(page).update(1)
  counter(heading).update(0)
  {
    set heading(numbering:"1.1",outlined:true)
    show heading.where(level:1):h=>{
      next()
      context{chapter.update(str(counter(heading).at(h.location()).first()));reset()}
      h
    }
    slot("body")
  }
  if present(slot("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    next()
    heading(level:1,numbering:"1.1")[Reference List]
    render-bib(slot("bibliography"),size:12pt,leading:1.8pt,entry-spacing:lead+12pt,hanging-indent:36pt)
  }
  for key in ("appendix","appendix-b","appendix-c","appendix-d"){
    let actual=slot(key)
    if present(actual){
      next()
      appendix.step()
      context{
        let letter=numbering("A",appendix.get().first())
        chapter.update(letter)
        reset()
        let label=get(key.replace("-","_")+"_title")
        heading-page(if present(label){[#letter #label]}else{[Appendix #letter]})
        counter(heading).update(0)
        set heading(numbering:(..ns)=>[#letter.#numbering("1.1",..ns.pos().filter(n=>n>0))],offset:1)
        actual
      }
    }
  }
}
