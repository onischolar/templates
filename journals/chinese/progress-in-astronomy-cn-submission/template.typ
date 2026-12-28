#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in ("",none,[])
 let song=(latin-serif,zh-serif).flatten()
 let hei=(latin-serif.slice(0,2),zh-sans).flatten()
 let fang=(latin-serif.slice(0,2),zh-fangsong).flatten()
 let f(size,v,font:song,bold:false)=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)
 let c(sz,v,font:song,bold:false,below:5.25pt)=block(width:100%,sticky:true,below:below,align(center,f(sz,v,font:font,bold:bold)))
 let rows=a.map(p=>p.affiliation_list).flatten()
 let keys=rows.map(u=>u.name).filter(ok).dedup()
 let trans(k)=rows.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(ok)
 let profiles(en:false)={
  let k=if en{"name_en"}else{"name"}
  let people=a.filter(p=>ok(p.at(k,default:none)))
  if people.len()>0{
   let relevant=people.map(p=>p.affiliation_list).flatten().map(u=>u.name).dedup()
   let labels=people.map(p=>{
    let u=p.affiliation_list.map(e=>e.name).filter(x=>x in keys and (not en or trans(x)!=none)).dedup()
    [#p.at(k)#if keys.len()>1 and u.len()>0{super(u.map(x=>str(keys.position(y=>x==y)+1)).join(","))}]
   })
   c(if en{10.5pt}else{12pt},labels.join(if en{",　"}else{"，"}),font:if en{latin-serif}else{fang},below:12pt)
   let addresses=keys.enumerate().map(((i,u))=>{
    let val=if en{trans(u)}else{u}
    if u in relevant and ok(val){[#if keys.len()>1{str(i+1)+".";h(.3em)}#val]}
   }).filter(ok)
   if addresses.len()>0{
    if en{block(width:100%,sticky:true,below:12pt,f(9pt,emph([( #addresses.join(";　") )]),font:latin-serif))}
    else{c(7.5pt,[（#addresses.join("；　")）],font:fang,below:12pt)}
   }
  }
 }
 let keyline(k,v,sticky:false)=if ok(v){block(width:100%,sticky:sticky,above:2.5pt,below:4.5pt,[#k#h(.35em)#v])}
 let first-note(n)=[]
 let issue=m("issue")
 let vol=m("volume")
 let front-foot={
  let d=(( [收稿日期：],m("received") ),( [修回日期：],m("revised") )).filter(((_,v))=>ok(v))
  let dates=if d.len()>0{d.map(((lab,v))=>[#f(7.5pt,lab,font:hei)#v]).join("；　")}
  let p=(( [资助项目：],if named{m("funding")} ),( [通讯作者：],if named{m("correspondence")} )).filter(((_,v))=>ok(v))
  if d.len()+p.len()>0{
   let items=if dates==none{()}else{(dates,)}
   footnote(numbering:first-note,(items+p.map(((lab,v))=>[#f(7.5pt,lab,font:hei)#v])).join(linebreak()))
  }
 }
 show:oni-academic-defaults
 set footnote(numbering: page-footnotes(n => "❶❷❸❹❺❻❼❽❾❿".clusters().at(n - 1, default: numbering("①", n))))
 set document(title:meta.title,author:a.map(p=>p.name))
 set page(paper:"a4",margin:(left:25mm,right:36.5mm,top:89pt,bottom:60.5mm),header-ascent:9pt,footer:none,
  header:context{
   let p=here().page()
   set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt)
   if p==1{move(dy:15pt,[
    #grid(columns:(90pt,1fr,70pt),align:(center,center,center),row-gutter:2.4pt,
     [#if ok(vol){[第 #vol 卷]}#if ok(vol) and ok(issue){h(.6em)}#if ok(issue){[第 #issue 期]}],
     f(12pt,[天　文　学　进　展]),
     [#if ok(vol){[Vol. #vol]}#if ok(vol) and ok(issue){[, ]}#if ok(issue){[No. #issue]}],
     m("month_zh"),[PROGRESS IN ASTRONOMY],m("month_en")
    )
    #v(1pt)#block(height:1.84pt,[#place(top+left,line(length:100%,stroke:.12mm))#place(bottom+left,line(length:100%,stroke:.12mm))])
   ])}else{
    let odd=calc.odd(p)
    let title=if ok(m("short_title")){m("short_title")}else{meta.title}
    let label=if a.len()==0{none}else if a.len()==1{a.first().name+"："}else{a.first().name+"，等："}
    grid(columns:(1fr,4fr,1fr),align:(left,center,right),inset:(x:9pt),
     if odd{if ok(issue){[#issue 期]}}else{str(p)},
     if odd{[#label#title]}else{[天 文 学 进 展]},
     if odd{str(p)}else{if ok(vol){[#vol 卷]}}
    )
    v(.5pt);line(length:100%,stroke:1pt)
   }
  })
 set text(font:song,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
 set footnote.entry(separator:line(length:105pt,stroke:.45mm),clearance:7pt,indent:19pt)
 show footnote.entry:set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show footnote.entry:e=>if e.note.numbering==first-note{block(width:100%,inset:(left:19pt),e.note.body)}else{e}
 set heading(numbering:(..args)=>args.pos().map(str).join("."))
 show heading:hg=>context{
  set par(first-line-indent:0pt,justify:false)
  let n=if hg.numbering!=none{counter(heading).display(hg.numbering)}else{none}
  let sz=if hg.level==1{14pt}else{10.5pt}
  block(width:100%,sticky:true,above:if hg.level==1{14.5pt}else{.5pt},below:if hg.level==1{8.5pt}else{.5pt},
   f(sz,[#if n!=none{n;h(.55em)}#hg.body],font:hei,bold:true))
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set align(center)
 show figure.caption:set text(font:hei,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.caption.where(position:top):c0=>block(sticky:true,c0)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
  }else{t}
 }
 show table:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 {
  set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  v(10pt)
  if named and ok(m("doi")){block(sticky:true,below:7pt,f(9pt,[#strong[doi:] #m("doi")]))}
  v(if named and ok(m("doi")){17pt}else{33pt})
  c(22pt,[#meta.title#front-foot],font:hei,bold:true,below:12pt)
  profiles()
  block(width:100%,inset:(x:21pt),above:7pt,below:6pt,[
   #set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   #set par(leading:4.5pt,spacing:4.5pt,justify:true)
   #keyline(f(9pt,[摘要：],font:hei,bold:true),s("abstract"))
   #if meta.keywords_list.len()>0{keyline(f(9pt,[关键词：],font:hei,bold:true),meta.keywords_list.join("；"))}
   #if ok(m("clc")) or ok(m("document_code")){
    keyline([],[
     #if ok(m("clc")){f(9pt,[中图分类号：],font:hei,bold:true);m("clc")}
     #if ok(m("document_code")){h(.8em);f(9pt,[文献标识码：],font:hei,bold:true);m("document_code")}
    ])
   }
  ])
 }
 slots.body
 if named and ok(s("acknowledgements")){
  block(width:100%,above:15.75pt,below:5.25pt,[#f(10.5pt,[致谢],font:hei,bold:true)#h(1em)#s("acknowledgements")])
 }
 if ok(s("bibliography")){
  block(width:100%,sticky:true,above:10pt,below:12pt,f(10.5pt,[参考文献：],font:hei,bold:true))
  {
   set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
   s("bibliography")
  }
 }
 if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(15mm)
  set text(font:latin-serif,lang:"en",size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6.75pt,spacing:6.75pt)
  if ok(m("title_en")){c(14pt,m("title_en"),font:latin-serif,bold:true,below:12pt)}
  profiles(en:true)
  keyline(strong[Abstract:],s("abstract-en"))
  if meta.keywords_en_list.len()>0{keyline(strong[Key words:],meta.keywords_en_list.join("; "))}
 }
 if ok(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
