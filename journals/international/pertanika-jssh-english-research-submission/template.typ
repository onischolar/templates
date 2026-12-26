#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let have(x)=x not in ("",none,[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if have(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>have(u.name))
  let all=aa.map(af).flatten()
  let uu=all.map(u=>u.name).dedup()
  let unit(k)={
    let u=all.find(u=>u.name==k and have(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let email(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let sr=latin-serif
  let rt=if have(get("running_title")) {get("running_title")} else {meta.title}
  set document(title:meta.title,author:aa.map(nm))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right,
    header:context if counter(page).get().first()>1 {
      set text(font:sr,size:12pt)
      align(left,block(width:100%,rt))
    })
  set text(font:sr,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:9.72pt,spacing:9.72pt,justify:true,first-line-indent:0pt)
  let head(c)=block(width:100%,above:21.72pt,below:9.72pt,sticky:true,align(left,c))
  let dot(c)=if c.text.ends-with(".") {c} else {[#c.]}
  set heading(numbering:none)
  show heading:it=>{
    let t=it.body
    if it.level==1 {head(strong(upper(t)))}
    else if it.level==2 {head(strong(t))}
    else if it.level==3 {head(strong(if t.has("text") {dot(t)} else {[#t.]}))}
    else {head(emph(strong(if t.has("text") {dot(t)} else {[#t.]})))}
  }
  show ref:it=>{
    let f=it.element
    if it.form=="normal" and f!=none and f.func()==heading {link(f.location(),f.body)} else {it}
  }
  set math.equation(numbering:"[1]",number-align:right)
  show math.equation.where(block:true):set block(above:28.96pt,below:28.96pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:5pt,y:3pt))
  show table:set par(justify:false)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
    set par(justify:false)
    let n=if it.numbering==none {[]} else {[ #it.counter.display(it.numbering)]}
    if it.kind==table {[#strong([#it.supplement#n])#linebreak()#emph(it.body)]}
    else {[#strong([#it.supplement#n.]) #it.body]}
  }))
  align(left,rt)
  pagebreak()
  if aa.len()>0 {
    align(left,strong(meta.title))
    v(9.72pt)
    set par(justify:false)
    let people=aa.map(a=>{
      let ns=af(a).map(u=>str(uu.position(k=>k==u.name)+1)).dedup().join(",")
      let cor=a.at("corresponding",default:false)
      [#nm(a)#if ns!="" or cor {super([#ns#if cor {[\*]}])}]
    })
    if people.len() < 2 {people.join()} else {
      [#people.slice(0,-1).join([, ]) and #people.last()]
    }
    for (i,k) in uu.enumerate() {linebreak();[#super(str(i+1)) #unit(k)]}
    let emails=aa.filter(a=>have(a.at("email",default:""))).map(a=>a.email).dedup()
    if emails.len()>0 {v(9.72pt);[E-mail addresses:];for e in emails {linebreak();email(e)}}
    if have(get("correspondence_details")) {v(9.72pt);for x in get("correspondence_details").split("\n") {if x!="" {par(x)}}}
    context {
      let list=query(figure).filter(f=>f.kind in (table,image) and f.numbering!=none)
      if list.len()>0 or have(get("illustration_colour_counts")) {
        v(9.72pt)
        [List of Table/Figure:]
        linebreak()
        for f in list {
          let n=counter(figure.where(kind:f.kind)).at(f.location())
          link(f.location(),[#f.supplement #numbering(f.numbering,..n).])
          [ ]
        }
        if have(get("illustration_colour_counts")) {linebreak();get("illustration_colour_counts")}
      }
    }
    pagebreak()
  }
  align(left,strong(meta.title))
  if "abstract" in slots {
    head(strong[ABSTRACT])
    slots.abstract
  }
  if have(get("keywords_list")) {
    v(9.72pt);[#strong[Keywords:] #get("keywords_list").sorted(key:x=>lower(x)).join(", ")]
  }
  pagebreak(weak:true)
  {
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    slots.body
  }
  if not blind and "acknowledgements" in slots {head(strong[ACKNOWLEDGEMENTS]);slots.acknowledgements}
  if slots.bibliography not in (none,[],[ ]) {
    pagebreak(weak:true)
    head(strong[REFERENCES])
    {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:36pt,leading:16.96pt,entry-spacing:16.96pt)}}
  }
  if "appendix" in slots {head(strong[SUPPLEMENTARY DATA]);slots.appendix}
}
