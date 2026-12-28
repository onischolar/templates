#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in(none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>has(a.at("email",default:"")))
  let symbols=("*","†","‡","§","¶","∥","**","††","‡‡")
  let sym(i)=symbols.at(i,default:str(i+1))
  let article=m("article_type",default:"Full Paper")
  let compact=article!="Full Paper"
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25mm,header:none,footer:context align(center,counter(page).display("1")),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:13pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:8.5pt,spacing:8.5pt,justify:true)
  set heading(numbering:if compact{none}else{"1.1"})
  show heading:set text(weight:"bold",size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:11pt,sticky:true)
  show heading.where(level:1):set heading(numbering:if compact{none}else{"1."})
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:7pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:13pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:11pt,below:11pt)
  // Native footnotes and CSL citations have separate counters.
  // Preserve author-supplied comments as linked Notes rather than inventing numbers.
  let note-id="jpsj-note-"
  set footnote.entry(separator:none)
  show footnote.entry:_=>none
  show footnote:n=>context {
    let i=query(footnote).position(x=>x.location()==n.location())
    if i!=none {super(link(label(note-id+str(i+1)),"N"+str(i+1)))}
  }
  {
    set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt,justify:false)
    if has(m("title")){text(size:16pt,weight:"bold",m("title"))}
    if authors.len()>0{
      v(12pt)
      authors.enumerate().map(((i,a))=>{
        let nums=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        let c=contacts.position(x=>x==a)
        [#a.at("name",default:"")#if nums.len()>0{super(nums.join(","))}#if c!=none{super(sym(c))}]
      }).join([, ])
      if orgs.len()>0{
        for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      }
      let ids=authors.filter(a=>has(a.at("orcid",default:"")))
      if ids.len()>0{
        text(size:12pt,ids.map(a=>{
          let id=a.orcid
          let url=if id.starts-with("http"){id}else{"https://orcid.org/"+id}
          [#a.at("name",default:""): #link(url,id)]
        }).join([; ]))
      }
    }
    if has(s("abstract")){v(21.5pt);block(width:100%,[Abstract: #s("abstract")])}
    let kw=m("keywords_list",default:())
    if kw.len()>0{[Keywords: #kw.join(", ")]}
  }
  if has(s("body")){pagebreak(weak:true);s("body")}
  if not blind and has(s("acknowledgements")){
    heading(numbering:none,[Acknowledgment])
    s("acknowledgements")
  }
  if not blind and has(s("author-contributions")){
    heading(numbering:none,[Author contributions])
    s("author-contributions")
  }
  let count-heads(c)={
    if c.func()==heading and c.at("level",default:1)==1 {1}
    else if c.has("children"){c.children.map(count-heads).fold(0,(a,b)=>a+b)}
    else if c.has("body"){count-heads(c.body)}
    else{0}
  }
  if has(s("appendix")){
    let saved=state("jpsj-body-counters",(0,0,0))
    context saved.update((counter(figure.where(kind:image)).get().first(),counter(figure.where(kind:table)).get().first(),counter(math.equation).get().first()))
    counter(heading).update(0)
    {
      let count=count-heads(s("appendix"))
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(numbering: n=>if count<=1{[Appendix:]}else{[Appendix #numbering("A",n):]})
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))·#n])
      show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))·#numbering("I",n)])
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))·#n)])
      if count==0{heading(level:1,numbering:none,[Appendix:])}
      s("appendix")
    }
    context {
      let values=saved.get()
      counter(figure.where(kind:image)).update(values.at(0))
      counter(figure.where(kind:table)).update(values.at(1))
      counter(math.equation).update(values.at(2))
    }
  }
  if has(s("bibliography")) or contacts.len()>0 or (not blind and has(m("present_address"))){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if not blind {
      for (i,a) in contacts.enumerate(){
        [#super(sym(i)) #if a.at("corresponding",default:false){[Corresponding author. ]}#a.email]
        parbreak()
      }
      if has(m("present_address")){[Present address: #m("present_address")]}
    }
    if has(s("bibliography")){render-bib(s("bibliography"),size:13pt,leading:8.5pt,entry-spacing:8.5pt,hanging-indent:18pt)}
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
  context {
    let figs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none)
    if has(s("figure-captions")) or figs.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,[Figure Captions])
      if has(s("figure-captions")){s("figure-captions")}
      else {
        for f in figs {
          let c=f.caption
          let n=c.counter.at(f.location()).first()
          let num=if f.numbering!="1" { [#numbering("A",calc.max(1,counter(heading).at(f.location()).first()))·#n] }else{numbering(f.numbering,n)}
          block(width:100%,link(f.location(),[#c.supplement #num. #c.body]))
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
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary Materials])
    s("supplementary")
  }
}
