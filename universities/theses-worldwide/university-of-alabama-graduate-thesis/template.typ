#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none {d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none {[]}else{x}}
 let has(k)=s(k)!=[]
 let blind=m("is_blind",d:false)
 let authors=if blind {()}else{m("authors",d:()).map(x=>x.name)}
 let who=authors.join(", ")
 let title=m("title")
 let thesis=m("kind",d:"dissertation")=="thesis"
 let degree=m("degree")
 let yr=m("year")
 let department=m("department")
 let g=15.6pt
 let one=1.8pt
 let flip()=pagebreak(weak:true)
 let single(c)={set par(first-line-indent:0pt,leading:one,spacing:one,justify:false);c}
 let centered(c)=align(center,single(c))
 let row(c)=block(width:100%,above:0pt,below:0pt,centered(c))
 let title-set=heading.where(level:1)
 let h(c,listed:true,source:none)=preserve-heading(source,heading(level:1,numbering:none,outlined:listed,c))
 let part(c,b,listed:true)={v(72pt);align(center,h(c,listed:listed));b;flip()}
 let folio(n)=context align(center,box(counter(page).display(n)))
 set document(title:title,author:authors)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:g,spacing:g,justify:false)
 show link:set text(fill:black)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:g,below:g,sticky:true)
 let lines(x)=x.split("\n").map(str.trim).filter(y=>y!="")
 let rosters=if blind {()}else{
  ((if m("chair")!=""{(m("chair")+", COMMITTEE CHAIR",)}else{()}) +
  (if m("cochair")!=""{(m("cochair")+", COMMITTEE CO-CHAIR",)}else{()})+
  lines(m("committee")).filter(x=>x not in (m("chair"),m("cochair"))).dedup())
 }
 let pyramid= context {
  let flat(s)={
   let words=s.split(regex("\\s+")).filter(x=>x!="")
   if words.len()==0{""}else{words.join(" ")}
  }
  let normalized=flat(title)
  let t=if normalized==""{""}else{upper(normalized)}
  let given=lines(m("title_lines")).map(upper)
  let w(x)=measure(box(x)).width
  let desc(xs)=range(1,xs.len()).all(i=>w(xs.at(i - 1))>=w(xs.at(i)))
  let words=t.split(" ").filter(x=>x!="")
  let n=words.len()
  let groups=()
  if given.len()>=3 and given.join(" ")==t and given.all(z=>w(z)<=468pt) and desc(given) {groups=given}
  else if n>=3 {
   let alternatives=()
   for a in range(1,n - 1) {
    let p=words.slice(0,a).join(" ")
    if w(p)<=468pt {
     for b in range(a + 1,n) {
      let q=words.slice(a,b).join(" ");let r=words.slice(b).join(" ")
      if w(q)<=468pt and w(r)<=468pt {
       let penalty=if desc((p,q,r)){0}else{10000}
       alternatives.push((penalty+calc.abs((w(p)-w(q))/1pt)+calc.abs((w(q)-w(r))/1pt),(p,q,r)))
      }
     }
    }
   }
   groups=alternatives.sorted(key:x=>x.first()).first(default:(0,())).last()
  }
  if groups.len()>0 {for (i,x) in groups.enumerate(){if i>0{v(g)};row(x)}}
  else {align(center,{set par(first-line-indent:0pt);t})}
 }
 v(72pt)
 pyramid
 v(43.2pt);row([by])
 if authors.len()>0{v(g);row(upper(who))}
 if rosters.len()>0{v(g);row(rosters.map(upper).join(linebreak()))}
 let compact=rosters.len()>5
 v(if compact {29.4pt}else{43.2pt});row(if thesis {[A THESIS]}else{[A DISSERTATION]})
 v(if compact {29.4pt}else{43.2pt})
 row([Submitted in partial fulfillment of the requirements\ for the degree of #degree#if department!="" {[\ in the #department]}\ in the Graduate School of\ The University of Alabama])
 v(if compact {43.2pt}else{70.8pt});row([TUSCALOOSA, ALABAMA]);if yr!=""{v(g);row(str(yr))}
 flip()
 if not blind and authors.len()>0 and yr!="" {v(1fr);row([Copyright #who #yr\ ALL RIGHTS RESERVED]);v(13.8pt);flip()}
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 counter(page).update(2)
 part([ABSTRACT],{
  s("abstract")
  let ks=m("keywords_list",d:())
  if ks.len()>0{parbreak();[Keywords: #ks.join(", ")]}
 })
 if not blind and has("dedication"){part([DEDICATION],s("dedication"))}
 if has("abbreviations"){part([LIST OF ABBREVIATIONS AND SYMBOLS],single(s("abbreviations")))}
 if not blind and has("acknowledgements"){part([ACKNOWLEDGEMENTS],s("acknowledgements"))}
 let listing(sel,depth:4)={
  set par(first-line-indent:0pt,leading:one,spacing:one)
  show outline.entry: e=>block(above:0pt,below:g,breakable:false,single(e))
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 part([CONTENTS],listing(heading),listed:false)
 let list(k,t)=context{
  let sel=figure.where(kind:k)
  if query(sel).any(x=>x.outlined){part(t,listing(sel,depth:none))}
 }
 list(table,[LIST OF TABLES]);list(image,[LIST OF FIGURES])
 context {
  if query(math.equation.where(block:true)).any(x=>x.numbering!=none){part([LIST OF EQUATIONS],listing(math.equation.where(block:true),depth:none))}
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 show heading.where(level:2):set text(style:"italic")
 set table(align:left+top,stroke:(_,y)=>(top:if y==0 {.9pt},bottom:if y==0 {.5pt}))
 show table.cell:set par(first-line-indent:0pt,leading:one,spacing:one,justify:false)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):f=>block(above:g,below:g,f)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
 show footnote.entry:set par(first-line-indent:0pt,leading:one,spacing:one)
 show quote.where(block:true):q=>single(q)
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let lvl(x)=x.fields().at("level",default:auto)
 let top(x)=x.func()==heading and (lvl(x)==1 or (lvl(x)==auto and x.fields().at("depth",default:1)==1))
 let body=s("body")
 if not seq(body).any(top){v(72pt)}
 for x in seq(body){
  if top(x) {
    flip();v(72pt);align(center,h(upper(x.body),source:x))
  }else{x}
 }
 if slots.at("bib_entries",default:()).len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  flip();v(72pt);align(center,h([REFERENCES]))
  {
   show link: l=>l.body
   {set par(first-line-indent:0pt,hanging-indent:36pt,leading:one,spacing:one); slots.at("bib_manual", default: none)}
   for entry in slots.at("bib_entries",default:()) {
    let target=entry.at("target",default:none)
    let index=entry.at("label",default:none)
    block(width:100%,above:0pt,below:g,breakable:false,{
     set par(first-line-indent:0pt,hanging-indent:36pt,leading:one,spacing:one)
     let item=if index==none {entry.body}else{[#index #entry.body]}
     if target==none {par(item)}else{[#par(item)#label(target)]}
    })
   }
  }
 }
 if has("appendix") {
  let content=seq(s("appendix"))
  let n=0
  let multi=content.filter(top).len()
  if multi==0 {flip();v(72pt);align(center,h([APPENDIX: SUPPLEMENTAL MATERIAL]));s("appendix")}
  else{
   let prefix=()
   for x in content {
    if top(x) {
      n+=1
      flip();v(72pt)
      if n==1 {
        let last=prefix.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(q=>q.first()).last(default:none)
        let anchor=if last!=none and prefix.at(last).func()==(context []).func(){prefix.at(last)}else{none}
        if anchor!=none {let removed=prefix.remove(last);anchor}
      }
      align(center,h([APPENDIX #numbering("A",n): #upper(x.body)],source:x))
      if n==1{prefix.join()}
    }else if n>0{x}else{prefix.push(x)}
   }
  }
 }
}
