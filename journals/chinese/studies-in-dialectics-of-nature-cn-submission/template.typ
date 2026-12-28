#import "/__oni__/prelude.typ": *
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
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let names(x)=x.affiliation_list.map(u=>u.name).filter(present).dedup()
 let units=a.map(names).flatten().dedup()
 let en=a.filter(x=>present(x.at("name_en",default:none)))
 let tr(u)=a.map(x=>x.affiliation_list).flatten().find(q=>q.name==u and present(q.at("name_en",default:none)))
 let eng=units.filter(u=>en.any(x=>u in names(x)) and tr(u)!=none)
 let num(u)=str(units.position(x=>x==u)+1)
 let show-authors(people,indices,english:false)=if people.len()>0{
  align(center,block(sticky:true,above:7pt,below:6pt,
   text(font:if english{latin-serif}else{zh-kai},size:12pt,weight:if english{"bold"}else{"regular"},people.map(x=>{
    let ns=names(x).filter(y=>y in indices)
    let n=if english{
     let n=x.name_en; let pos=n.position(" ")
     if pos==none{n}else{upper(n.slice(0,pos))+n.slice(pos)}
    }else if x.name.matches(regex("^[一-龥]{2}$")).len()>0{x.name.clusters().join("　")}else{x.name}
    [#n#if ns.len()>0{super(ns.map(num).join(","))}]
   }).join(if english{", "}else{",　"}))))
  if indices.len()>0{
   set par(leading:8.5pt,spacing:8.5pt,first-line-indent:0pt,justify:false)
   let left=if english{"("}else{"（"}
   let right=if english{")"}else{"）"}
   let u=indices.enumerate().map(((i,key))=>[
    #if i==0{left}#num(key).#if english{[ #tr(key).name_en]}else{key}#if i==indices.len()-1{right}else{[；]}
   ])
   for row in u{align(center,row)}
  }
 }
 let field(l,v)=if present(v){par([#strong(l)#v])}
 let caps(t,size,face)=align(center,block(width:100%,sticky:true,below:7pt,text(size:size,font:face,weight:"bold",t)))
 let spine(t)=block(sticky:true,above:9pt,below:5pt,text(font:zh-sans,t))
 set page(width:595.3pt,height:841.9pt,margin:(x:73.7pt,top:51.05pt,bottom:62pt),header:counter(footnote).update(0),
   footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))),footer-descent:0pt)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:9.5pt,spacing:9.5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:28%,stroke:.45pt),clearance:7pt,gap:5pt,indent:0pt)
 show footnote.entry:set text(font:(latin-serif,zh-serif).flatten(),size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
 show footnote.entry:it=>pad(bottom:12pt,it)
 set heading(numbering:(..p)=>{
  let path=p.pos(); numbering(("一、","1.","（1）","（a）").at(calc.min(path.len()-1,3)),path.last())
 })
 show heading:it=>context{
  let v=if it.body==[结语]{[结#h(1em)语]}else{it.body}
  let n=if it.numbering==none{none}else{counter(heading).display(it.numbering)}
  block(width:100%,sticky:true,above:if it.level==1{10pt}else{6pt},below:5pt,
    text(font:if it.level<=2{zh-sans}else{zh-serif},size:if it.level==1{12pt}else{10.5pt},weight:"bold",[#n#v]))
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set text(size:10.5pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let note=if a.len()>0 and (present(f("funding")) or present(f("bio")) or present(s("acknowledgements"))){
  (("基金项目：",f("funding")),("作者简介：",f("bio")),("致谢：",s("acknowledgements")))
   .filter(x=>present(x.last())).map(x=>[#strong(x.first())#x.last()]).join(linebreak())
 }
 caps([#meta.title#if note!=none{footnote(numbering:n=>text("*"),note)}],18pt,zh-fangsong)
 if note!=none{counter(footnote).update(0)}
 if present(f("subtitle")){caps(f("subtitle"),13pt,zh-fangsong)}
 show-authors(a,units)
 {
  set par(leading:20.7pt,spacing:20.7pt)
  field("摘要：",if present(s("abstract")){text(font:zh-kai,s("abstract"))}else{none})
 }
 {
  set par(leading:7.5pt,spacing:7.5pt)
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if present(f("clc")) or present(f("doc_code")){
   par([#if present(f("clc")){[#strong[中图分类号：]#f("clc")]}#if present(f("doc_code")){[#if present(f("clc")){h(2em)}#strong[文献标识码：]#f("doc_code")]}])
  }
 }
 slots.body
 if present(s("appendix")){render-appendix(s("appendix"))}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){spine[参考文献];slots.bibliography}
 {
  set text(font:latin-serif,lang:"en")
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:0pt)
  if present(f("title_en")){v(7pt);caps(f("title_en"),14pt,latin-serif)}
  show-authors(en,eng,english:true)
  field("Abstract: ",s("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}
 }
}
