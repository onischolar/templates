#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let au=if named {meta.authors}else{()}
 let get(o,k)={let x=o.at(k,default:"");if x==none {""}else{x}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=au.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(u)=units.position(n=>n==u)+1
 let en(u)={let s=rec.find(r=>r.name==u and has(get(r,"name_en")));if s==none {""}else{s.name_en}}
 let flagged=au.filter(a=>a.at("corresponding",default:false)==true)
 let tx(c,s:10.5pt,f:zh-fangsong,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let line(c,above:0pt,below:0pt)=block(width:100%,breakable:true,above:above,below:below,c)
 let bio=named and has(val("author_biography"))
 let fund=named and has(val("funding"))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let group=au.filter(a=>has(get(a,k)))
   let active=group.map(own).flatten().dedup()
   if group.len()>0 {
    let names=group.map(a=>{
      let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
      [#if english {underline(get(a,k))}else{get(a,k)}#if units.len()>1 and ids.len()>0 {super(typographic:false,size:.58em,ids.join(","))}]
    })
    line(names.join(if english {", "}else{"，"}),below:3pt)
    let rows=units.filter(u=>u in active and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {line(if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},below:3pt)}
   }
 }
 let row(k,x)=if has(x) {line([#tx(k,w:"bold")#h(.7em)#x],below:3pt)}
 show:oni-academic-defaults
 set document(title:meta.title,author:au.map(a=>a.name))
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-fangsong,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show footnote.entry:n=>if n.note.numbering!=none and numbering(n.note.numbering,1)==[] {n.note.body}else{n}
 set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
 set text(font:zh-fangsong,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(first-line-indent:(amount:15.75pt,all:true),leading:9pt,spacing:9pt,justify:false)
 set heading(numbering:"1.1")
 show heading:hd=>context {
  let d=hd.at("depth",default:1)
  set par(first-line-indent:0pt)
  block(sticky:true,above:if d==1 {9pt}else{4.5pt},below:4.5pt,tx([#if hd.numbering!=none {
    let n=counter(heading).display(hd.numbering)
    if d<=2 {strong(n)}else{n}
    h(.6em)
  }#hd.body]))
 }
 set table(stroke:none,inset:(x:4pt,y:2.5pt))
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
  let h0=t.children.at(0,default:none)
  if h0!=none and h0.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
    table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..h0.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.8pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
  set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  line([#tx(meta.title,w:"bold")#if bio or fund {footnote(numbering:n=>[],{
    if fund {line([#strong[基金项目：]#val("funding")])}
    if bio {line([#strong[作者简介：]#val("author_biography")])}
  })}],below:4.5pt)
  byline()
  row([摘要],slots.at("abstract",default:none))
  if meta.keywords_list.len()>0 {row([关键词],meta.keywords_list.join("；"))}
  line([#if has(val("clc")) {strong[中图分类号：];val("clc");h(1em)}#strong[文献标识码：] A],below:9pt)
  {
   set text(lang:"en")
   if has(val("title_en")) {line(tx(val("title_en"),w:"bold"),below:4.5pt)}
   byline(english:true)
   row([Abstract],slots.at("abstract-en",default:none))
   if meta.keywords_en_list.len()>0 {row([Key words],meta.keywords_en_list.join("; "))}
  }
 }
 v(9pt)
 slots.body
 if "appendix" in slots {
   let app-label = [附录]
   let app = slots.appendix
   let app-number(..args) = {
     let ns = args.pos()
     if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
   }
   let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
   set heading(numbering: app-number, supplement: app-label)
   counter(heading).update(0)
   counter(figure.where(kind: image)).update(0)
   counter(figure.where(kind: table)).update(0)
   counter(math.equation).update(0)
   show heading.where(level: 1): h => {
     counter(figure.where(kind: image)).update(0)
     counter(figure.where(kind: table)).update(0)
     counter(math.equation).update(0)
     h
   }
   show figure.where(kind: image): set figure(numbering: app-item-number)
   show figure.where(kind: table): set figure(numbering: app-item-number)
   show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
   let children = app.at("children", default: (app,))
   if not children.any(h => h.func() == heading and h.depth == 1) {
     heading(numbering: none, [#app-label A])
     counter(heading).update(1)
   }
   app
 }
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  block(sticky:true,above:12pt,below:6pt,tx([参考文献：],w:"bold"))
  ({render-bib(slots.at("bib_manual",default:none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})
 }
}
