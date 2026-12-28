#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in ("",none,[])
 let song=(latin-serif,zh-serif).flatten()
 let hei=(latin-serif.slice(0,2),zh-sans).flatten()
 let units=a.map(p=>p.affiliation_list).flatten()
 let zh-units=units.map(u=>u.name).filter(ok).dedup()
 let en-value(k)=units.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(ok)
 let title-line(v,sz,font)=block(width:100%,sticky:true,above:6pt,below:6pt,
  align(center,text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,weight:"bold",v)))
 let field(k,v,sticky:false)=if ok(v){
  block(width:100%,sticky:sticky,above:3pt,below:4pt,[#strong(k)#v])
 }
 let profiles(en:false)={
  let key=if en{"name_en"}else{"name"}
  let people=a.filter(p=>ok(p.at(key,default:none)))
  let relevant=people.map(p=>p.affiliation_list).flatten().map(u=>u.name).dedup()
  let show-numbers=zh-units.len()>1
  if people.len()>0{
   let row=people.map(p=>{
    let ids=p.affiliation_list.map(u=>u.name).filter(u=>u in zh-units and (not en or en-value(u)!=none)).dedup()
    [#p.at(key)#if show-numbers and ids.len()>0{super(ids.map(u=>str(zh-units.position(z=>z==u)+1)).join(","))}]
   }).join(if en{", "}else{"，"})
   block(width:100%,sticky:true,below:4pt,align(center,row))
   let rows=zh-units.enumerate().map(((i,u))=>{
    let val=if en{en-value(u)}else{u}
    if u in relevant and ok(val){[#if show-numbers{str(i+1)+".";h(.25em)}#val]}
   }).filter(ok)
   if rows.len()>0{block(width:100%,sticky:true,below:4pt,align(center,rows.join(if en{"; "}else{"；"})))}
  }
 }
 show:oni-academic-defaults
 set document(title:meta.title,author:a.map(p=>p.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:song,lang:"zh",size:11pt,top-edge:11pt,bottom-edge:0pt)
 set par(justify:true,first-line-indent:(amount:22pt,all:true),leading:5.5pt,spacing:5.5pt)
 set heading(numbering:(..n)=>n.pos().map(str).join("."))
 show heading:it=>context{
  let n=if it.numbering!=none{counter(heading).display(it.numbering)}else{none}
  set par(first-line-indent:0pt)
  block(width:100%,sticky:true,above:9pt,below:5.5pt,text(font:hei,weight:"bold",[
   #if n!=none{n;h(.4em)}#it.body
  ]))
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set align(center)
 show figure.caption:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show table:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 {
  set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  title-line(meta.title,17pt,hei)
  profiles()
  field("摘要：",s("abstract"),sticky:meta.keywords_list.len()>0)
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  {
   set text(font:latin-serif,lang:"en")
   if ok(m("title_en")){title-line(m("title_en"),14pt,latin-serif)}
   profiles(en:true)
   field("Abstract: ",s("abstract-en"))
   if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if named{
   field("第一作者：",m("first_author_info"))
   field("通讯联系人：",m("corresponding_author_info"))
   if ok(m("funding")) or ok(m("funding_en")){
    field("基金项目：",m("funding"))
    field("Funding: ",m("funding_en"))
   }else if m("no_funding")==true{field("基金项目：","无基金资助。")}
  }
 }
 v(6pt)
 slots.body
 if named and ok(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
 if slots.bib_entries.len()>0 or ok(s("bibliography")){
  heading(numbering:none)[参考文献]
  set text(font:song,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("bibliography")){s("bibliography")}else{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}
 }
 if ok(s("appendix")){render-appendix(s("appendix"))}
}
