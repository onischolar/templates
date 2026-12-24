#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif,latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let blind=get("is_blind")==true
  let part=get("output_part",d:"proof")
  let byline=not blind and part!="main"
  let main=blind or part!="title"
  let authors=if byline {get("authors",d:())} else {()}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let units=pool.map(u=>u.name).dedup()
  let address(k)={
    let q=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if q==none {k} else {q.name_en}
  }
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let mt=meta.title
  let s(c,n:10.5pt,w:"regular")=text(font:latin-serif,size:n,top-edge:n,bottom-edge:0pt,weight:w,lang:"en",c)
  let block-line(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
  let page-margins=(top:113.4pt,bottom:82.2pt,x:65.2pt)
  let band(title)=block-line(s(title,n:12pt,w:"bold"),above:18pt,below:8.7pt,sticky:true)
  set document(title:mt,author:authors.map(nm))
  set text(font:latin-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:7.65pt,spacing:7.65pt)
  set heading(numbering:"1.1")
  show heading: it=>block-line({
    set par(justify:false,first-line-indent:0pt)
    [#s([#if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()));h(if it.level==1 {.66em}else{.45em})}#it.body],n:12pt,w:"bold")]
  },above:if it.level==1 {18.15pt} else {10pt},below:8.7pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right+bottom)
  set table(stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:(x:5pt,y:3pt))
  show table: t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show table: set par(justify:false,first-line-indent:0pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption: f=>align(center,block-line({
    set par(justify:false,first-line-indent:0pt,leading:7.65pt,spacing:7.65pt)
    [#strong[#f.supplement #f.counter.display(f.numbering)] #f.body]
  },sticky:f.kind==table))
  let kind=get("article_type")
  let title-page(c)={
    set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
    if has(kind) {block-line(s(kind,n:12pt,w:"bold"),below:22pt,sticky:true)}
    block-line(s(mt,n:16pt,w:"bold"),below:25pt,sticky:true)
    if c {
      if authors.len()>0 {
        block-line(authors.map(a=>{
          let k=own(a).map(u=>u.name).dedup().map(n=>str(units.position(x=>x==n)+1)).join(",")
          let tag=k+if a.at("corresponding",default:false)==true {"*"}else{""}
          [#s(nm(a),n:12pt)#if tag!="" {super(tag)}]
        }).join(", "),below:6pt)
        for (i,k) in units.enumerate() {
          block-line(s([#super(str(i+1)) #address(k)]),below:3pt)
        }
        for a in authors {
          let e=a.at("email",default:"")
          if has(e) {block-line(s([#nm(a): #mail(e)]),below:4pt)}
        }
      }
      if has(get("funding_statement")) {band([Funding]); get("funding_statement");parbreak()}
      if "acknowledgements" in slots {band([Acknowledgments]); slots.acknowledgements}
      if has(get("author_contributions")) {band([Author contributions]);get("author_contributions");parbreak()}
      if has(get("competing_interests")) {band([Conflict of interest]);get("competing_interests");parbreak()}
    }
  }
  if byline {
    set page(paper:"a4",margin:page-margins,header:none,footer:none)
    title-page(true)
  }
  if main {
    if byline {pagebreak(weak:true)}
    set page(paper:"a4",margin:page-margins,header-ascent:27.45pt,footer:none,
      header:context {
        let start=query(<jzusa-main-start>).at(0,default:none)
        let p=if start==none {here().page()} else {here().page() - start.location().page() + 1}
        set text(font:latin-sans,size:7pt,top-edge:7pt,bottom-edge:0pt,style:"italic",lang:"en")
        set par(justify:false,first-line-indent:0pt)
        let short=[J Zhejiang Univ-Sci A]
        let pg=str(p)
        if calc.even(p) {align(left,box(inset:(left:10.8pt),[#pg~|~#short]))}
        else {align(right,box(inset:(right:10.8pt),[#short~|~#pg]))}
      })
    if byline {counter(page).update(1)}
    [#metadata(none)<jzusa-main-start>]
    if not has(kind) {v(35.4pt)}
    title-page(false)
    if "abstract" in slots {
      block-line({
        set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
        set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
        [#strong[Abstract:] #slots.abstract]
      },below:15pt)
    }
    let keys=get("keywords_list",d:())
    if keys.len()>0 {
      block-line({
        set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
        set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
        [#strong[Key words:] #keys.join("; ")]
      },below:18pt)
    }
    slots.body
    if has(get("data_availability")) {band([Data availability]); get("data_availability");parbreak()}
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      band([References])
      set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
      set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
      ({render-bib(slots.at("bib_manual", default: none), hanging-indent:21pt, leading:8.7pt, entry-spacing:8.7pt);
if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:21pt,leading:8.7pt,entry-spacing:8.7pt)}})
    }
    if has(get("supplementary_materials")) {band([Electronic supplementary materials]); get("supplementary_materials")}
    if "appendix" in slots {slots.appendix}
  }
}
