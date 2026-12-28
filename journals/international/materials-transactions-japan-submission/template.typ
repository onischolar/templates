#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let xs=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if xs.len()>0{xs}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:(top:35mm,bottom:30mm,x:30mm),
    header:none,footer:context align(center,counter(page).display("1")),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:11.5pt,spacing:11.5pt,justify:true)
  set par.line(numbering:"1",number-clearance:17pt,numbering-scope:"page")
  show table:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  set figure(gap:7pt)
  set figure.caption(separator:[  ])
  show figure.caption:set text(size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:11pt,below:11pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:11.5pt,justify:false)
  show heading:set block(above:11.5pt,below:11.5pt,sticky:true)
  set math.equation(numbering:"(1)")
  // The journal asks authors to incorporate explanatory notes among references.
  // Retain actual user notes as linked, separately marked endnotes rather than
  // silently dropping them or pretending that CSL and native note counters agree.
  let note-id="mt-note-"
  set footnote.entry(separator:none)
  show footnote.entry:_=>none
  show footnote:n=>context {
    let i=query(footnote).position(x=>x.location()==n.location())
    if i!=none{super(link(label(note-id+str(i+1)),"N"+str(i+1)))}
  }
  if has(s("graphical-abstract")){
    align(center,text(size:20pt,[Graphical Abstract]))
    {
      show figure.where(kind:image):set figure(numbering:none)
      s("graphical-abstract")
    }
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:11.5pt,spacing:11.5pt)
    if has(m("manuscript_number")){m("manuscript_number")}
    if has(m("title")){block(width:100%,text(size:16pt,m("title")))}
    if authors.len()>0{
      block(above:22pt,below:11pt,authors.enumerate().map(((i,a))=>{
        let ns=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
      }).join([, ]))
      if orgs.len()>0{
        for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if contacts.len()>0{
        block(above:11pt,[*Corresponding author, E-mail:* #contacts.map(a=>a.email).join("; ")])
      }
      if has(m("author_note")){m("author_note")}
    }
    if has(s("abstract")){
      block(above:12pt,text(size:12pt,style:"italic",{
        set par(leading:12pt,spacing:12pt,first-line-indent:0pt)
        s("abstract")
      }))
    }
    if m("keywords_list",default:()).len()>0{
      v(22pt)
      emph([Keywords: #m("keywords_list",default:()).join(", ")])
    }
  }
  if has(s("body")){pagebreak(weak:true);s("body")}
  if not blind and has(s("acknowledgements")){
    pagebreak(weak:true)
    heading(numbering:none,[Acknowledgement]);s("acknowledgements")
  }
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:10.5pt,leading:11.5pt,entry-spacing:11.5pt,hanging-indent:18pt)
  }
  context {
    let notes=query(footnote)
    if notes.len()>0{
      heading(numbering:none,[Notes])
      for (i,n) in notes.enumerate(){
        block(width:100%,{
          set par(first-line-indent:0pt)
          [#metadata(none)#label(note-id+str(i+1))#link(n.location(),"N"+str(i+1)). #n.body]
        })
      }
    }
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    let saved=state("mt-body-counters",(0,0,0))
    context saved.update((counter(figure.where(kind:image)).get().first(),counter(figure.where(kind:table)).get().first(),counter(math.equation).get().first()))
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
    {
      set heading(numbering:"A.1", supplement: [Appendix])
      set figure(numbering:n=>"A"+str(n))
      set math.equation(numbering:n=>"(A"+str(n)+")")
      s("appendix")
    }
    context {
      let values=saved.get()
      counter(figure.where(kind:image)).update(values.at(0))
      counter(figure.where(kind:table)).update(values.at(1))
      counter(math.equation).update(values.at(2))
    }
  }
  if has(s("figure-captions")) or has(s("tables")) or has(s("figures")){
    pagebreak(weak:true)
    heading(numbering:none,[List of Captions of Tables and Figures])
    if has(s("figure-captions")){s("figure-captions")}
    else{
      context{
        for k in (table,image){
          for f in query(figure).filter(f=>f.kind==k and f.caption!=none and f.numbering!=none){
            let c=f.caption
            let number=if f.numbering==none{""}else{numbering(f.numbering,..c.counter.at(f.location()))}
            block(width:100%,link(f.location(),[#c.supplement #number #c.body]))
          }
        }
      }
    }
    {
      show figure.where(kind:table):f=>{pagebreak(weak:true);f}
      show figure.where(kind:image):f=>{pagebreak(weak:true);f}
      if has(s("tables")){pagebreak(weak:true);s("tables")}
      if has(s("figures")){pagebreak(weak:true);s("figures")}
    }
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary materials])
    s("supplementary")
  }
}
