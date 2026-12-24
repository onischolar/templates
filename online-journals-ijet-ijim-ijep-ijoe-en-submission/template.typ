#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": latin-serif, mono-stack
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let has(x)=x not in ("",none,[],())
  let aa=if get("is_blind")==true {()} else {meta.at("authors",default:())}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let us=aa.map(af).flatten()
  let keys=us.map(u=>u.name).dedup()
  let unit(k)={
    let u=us.find(x=>x.name==k and has(x.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let email(x)=link("mailto:"+x,text(font:mono-stack.at(2),x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws))))
  let sr=latin-serif.at(1)
  set document(title:meta.title,author:aa.map(nm))
  set page(paper:"a4",margin:(x:44mm,y:52mm))
  set text(font:sr,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:5mm,all:true))
  let hd(c,primary:true)=block(width:100%,above:18pt,below:if primary {12pt} else {8pt},sticky:true,
    align(left,text(size:if primary {12pt} else {10pt},top-edge:if primary {12pt} else {10pt},bottom-edge:0pt,weight:"bold",c)))
  set heading(numbering:"1.1")
  show heading:it=>hd(
    if it.numbering==none {it.body} else {context {
      let n=counter(heading).display(it.numbering)
      grid(columns:(calc.max(10mm,measure(n).width+5pt),1fr),n,it.body)
    }},
    primary:it.level==1)
  show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show table:set par(leading:2pt,spacing:2pt,justify:false,first-line-indent:0pt)
  set table(inset:(x:3pt,y:2pt),stroke:.45pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,{
    set par(first-line-indent:0pt,justify:false)
    [#it.supplement#if it.numbering!=none {[ #it.counter.display(it.numbering).]} #it.body]
  }))
  set figure(gap:6pt)
  {
    set par(first-line-indent:0pt,justify:false)
    align(center,{
      set par(leading:3pt,spacing:3pt)
      text(size:14pt,top-edge:13.1pt,bottom-edge:0pt,weight:"bold",meta.title)
    })
    if aa.len()>0 {
      v(12pt)
      let people=aa.map(a=>{
        let ns=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup().join(",")
        [#nm(a)#if ns!="" {super(ns)}#if a.at("corresponding",default:false) {[\*]}]
      })
      align(center,{
        people.join([, ])
        for (i,k) in keys.enumerate() {linebreak();[#super(str(i+1)) #unit(k)]}
        for e in aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>a.email).dedup() {
          linebreak();email(e)
        }
      })
    }
  }
  if "abstract" in slots or has(get("keywords_list")) {
    block(inset:(x:10mm),above:36pt,below:24pt,{
      set par(first-line-indent:(amount:5mm,all:true),justify:true)
      if "abstract" in slots {[#strong[Abstract]—#slots.abstract]}
      if has(get("keywords_list")) {
        if "abstract" in slots {v(18pt)}
        [#strong[Keywords]—#get("keywords_list").join(", ")]
      }
    })
  }
  slots.body
  if get("is_blind")!=true and "acknowledgements" in slots {heading(level:1,[Acknowledgments]);slots.acknowledgements}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,[References])
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    manual-and-structured-bib(slots,entries:slots.bib_entries,mode:"grid",leading:2pt,entry-spacing:2pt)
  }
  if aa.len()>0 and has(get("author_biographies")) {
    heading(level:1,[Authors])
    for (i,t) in get("author_biographies").split("\n").enumerate() {
      let a=aa.at(i,default:none)
      if t!="" {par([#if a!=none {strong(nm(a));[ ]}#t])}
    }
  }
  if "appendix" in slots {slots.appendix}
}
