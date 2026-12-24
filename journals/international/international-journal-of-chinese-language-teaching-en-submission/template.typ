#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let blind=get("is_blind")==true
  let authors=if blind {()} else {get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let address(k)={
    let q=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if q==none {k} else {q.name_en}
  }
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let marks=a=>a.at("corresponding",default:false)==true
  let leading=15.6pt
  let band(c)=block(width:100%,above:12pt,below:6pt,sticky:true,strong(c))
  let note-kind=<ijclt-note>
  let notes()=context {
    let items=query(note-kind)
    if items.len()>0 {
      band([Notes])
      for (i,n) in items.enumerate() {
        block(width:100%,below:7pt,{
          set par(first-line-indent:0pt,justify:false)
          [#super(str(i+1)) #n.value]
        })
      }
    }
  }
  set document(title:meta.title,author:authors.map(nm))
  set page(paper:"a4",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:false,first-line-indent:(amount:.5in,all:true),leading:leading,spacing:leading)
  set heading(numbering:"1.1")
  show heading: it=>block(width:100%,sticky:true,above:if it.level==1 {12pt}else{8pt},below:7pt,{
    set par(first-line-indent:0pt,justify:false)
    if it.level==1 {align(center,strong(it))} else if it.level==2 {strong(it)}
    else if it.level==3 {strong(emph(it))} else {emph(it)}
  })
  set math.equation(numbering:"(1)",number-align:right+bottom)
  set table(stroke:(_,y)=>(top:if y==0 {.55pt},bottom:if y==0 {.55pt}),inset:(x:4pt,y:3pt))
  show table:it=>block(breakable:true,stroke:(bottom:.55pt),it)
  show table:set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:it=>{
    let b=block(width:100%,sticky:it.kind==table,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      [#it.supplement #it.counter.display(it.numbering)#linebreak()#emph(it.body)]
    })
    if it.kind==table {align(left,b)} else {align(center,b)}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:n=>context {
    let i=query(selector(note-kind).before(here(),inclusive:false)).len()+1
    [#metadata(n.body)#note-kind#super(str(i))]
  }
  {
    set par(justify:false,first-line-indent:0pt,leading:leading,spacing:leading)
    block(width:100%,below:12pt,sticky:true,align(center,text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",meta.title)))
    if authors.len()>0 {
      let roster=authors.map(a=>(author:a,units:own(a).map(u=>u.name).dedup()))
      let groups=()
      for r in roster {
        if groups.len()>0 and groups.last().units==r.units {
          let g=groups.pop()
          groups.push((units:g.units,people:g.people+(r.author,)))
        } else {groups.push((units:r.units,people:(r.author,)))}
      }
      for g in groups {
        block(width:100%,below:5pt,align(center,g.people.map(a=>[#nm(a)#if marks(a) {super("*")}]).join(", ")))
        for u in g.units {block(width:100%,below:7pt,align(center,address(u)))}
      }
      for a in authors.filter(marks) {
        let e=a.at("email",default:"")
        if has(e) {block(width:100%,below:6pt,align(center,[Correspondence: #nm(a), #mail(e)]))}
      }
    }
    if "abstract" in slots {band([Abstract]);slots.abstract}
    let kw=get("keywords_list",d:())
    if kw.len()>0 {block(width:100%,above:10pt,below:12pt,[#emph[Keywords:] #kw.join(", ")])}
  }
  slots.body
  if not blind and "acknowledgements" in slots {band([Acknowledgements]); slots.acknowledgements}
  if not blind and has(get("funding_statement")) {band([Funding]);get("funding_statement");parbreak()}
  notes()
  if "appendix" in slots {slots.appendix}
  if (slots.bibliography not in (none,[])) {
    band([References])
    render-bib(slots.at("bib_manual", default: none), leading: leading, entry-spacing: leading, hanging-indent: .5in);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.5in,leading:leading,entry-spacing:leading)}
  }
  if not blind and "biography" in slots {band([Author bio]);slots.biography}
  else if not blind and has(get("author_bio")) {band([Author bio]);get("author_bio")}
}
