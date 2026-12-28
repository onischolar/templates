#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let en=latin-serif
 let cf=(..latin-serif,..zh-serif)
 let z=10.5pt
 let g=20.7pt
 let q(v,x,font:cf,w:"regular")=text(font:font,size:x,top-edge:x,bottom-edge:0pt,weight:w,v)
 let centered(v,x,font:cf,after:0pt,w:"regular")=block(width:100%,sticky:true,below:after,{
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  align(center,q(v,x,font:font,w:w))
 })
 let lead(k,value,font:cf)=if p(value){pad(left:21pt,right:21pt,{
  set par(first-line-indent:(amount:18pt,all:true),leading:22.2pt,spacing:22.2pt,justify:false)
  par(q([#k#if p(k){h(.45em)}#value],9pt,font:font))
 })}
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:90pt,y:72pt),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:cf,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:30%,stroke:.4pt),clearance:7pt,gap:7.6pt,indent:0pt)
 show footnote.entry:set text(font:cf,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt)
 let levels=("一、","（一）","1.","（1）")
 set heading(numbering:(..r)=>numbering(levels.at(calc.min(r.pos().len()-1,3)),r.pos().last()))
 show heading:x=>context{
  let i=x.level
  block(width:100%,sticky:true,above:g,below:g,{
   set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
   pad(left:21pt,q([#if x.numbering!=none{counter(heading).display(x.numbering)}#x.body],z,font:if i==2{zh-kai}else{cf},w:if i==1{"bold"}else{"regular"}))
  })
 }
 let tar=slots.bib_entries.map(x=>x.target).filter(p).map(label)
 show link:x=>if not other-style and (x.dest in tar) {x.body}else{x}
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.7em)])
 show figure.caption:set align(center)
 show figure.caption:set text(size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(align:left,stroke:none,inset:(x:3pt,y:3.6pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(r=>r.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show math.equation:set math.equation(numbering:"（1）")
 let authors-for=(:)
 let no-unit=()
 for x in a{
  let us=x.affiliation_list.map(y=>y.name).filter(p).dedup()
  if us.len()==0{no-unit.push(x.name)}
  for y in us{authors-for.insert(y,authors-for.at(y,default:())+(x.name,))}
 }
 let author-info=authors-for.pairs().map(((unit,people))=>[#people.join("、")，#unit])
 if no-unit.len()>0{author-info.push(text(no-unit.join("、")))}
 let en-auth=a.filter(x=>p(x.at("name_en",default:none)))
 let enunits=()
 for x in en-auth{
  for y in x.affiliation_list{
   let tr=y.at("name_en",default:none)
   if p(tr) and not enunits.any(u=>u.at(0)==y.name){enunits.push((y.name,tr))}
  }
 }
 let en-names=en-auth.map(x=>{
  let us=x.affiliation_list.map(y=>y.name).dedup()
  let ns=range(enunits.len()).filter(i=>enunits.at(i).at(0) in us).map(i=>str(i+1))
  [#x.name_en#if enunits.len()>1 and ns.len()>0{super(ns.join(","))}]
 })
 v(11pt)
 centered([#meta.title#if not meta.is_blind and p(f("funding")){footnote(numbering:_=>text("*"),f("funding"))}],16pt,after:13pt,w:"bold")
 if a.len()>0{
  centered([#a.map(x=>x.name).join("　")#if author-info.len()>0 or p(f("author_profile")){footnote(numbering:_=>[],[作者简介 #author-info.join("；")#if p(f("author_profile")){[。#f("author_profile")]}])}],14pt,after:18pt)
 }
 if p(s("abstract")){lead([[摘 要]],s("abstract"))}
 if meta.keywords_list.len()>0{lead([[关键词]],meta.keywords_list.join("；"))}
 let codes=()
 if p(f("clc")){codes.push([[中图分类号] #f("clc")])}
 if p(f("document_mark")){codes.push([[文献标识码] #f("document_mark")])}
 if p(f("article_number")){codes.push([[文章编号] #f("article_number")])}
 if codes.len()>0{lead([],codes.join([#h(1.4em)]))}
 counter(footnote).update(0)
 s("body")
 let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
 if p(s("appendix")){render-appendix(s("appendix"), bare:{centered([附录],12pt,w:"bold")})}
 if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
  if not other-style and slots.at("bib_manual",default:none) not in (none,[],[ ],"") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if other-style and (slots.bib_entries.len() > 0 or slots.at("bibliography",default:none) not in (none,[],[ ],"") or slots.at("bib_manual",default:none) not in (none,[],[ ],"")) {
    parbreak()
    slots.at("bibliography", default: none)
  }
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0 or p(f("jel")){
  v(15pt)
  if p(f("title_en")){centered(f("title_en"),16pt,font:en,after:11pt)}
  if en-names.len()>0{centered(en-names.join([#h(1.3em)]),12pt,font:en,after:12pt)}
  if enunits.len()>0{
   let parts=range(enunits.len()).map(i=>[ #if enunits.len()>1{str(i+1)+". "}#enunits.at(i).at(1)])
   centered([( #parts.join("; ") )],10.5pt,font:en,after:13pt)
  }
  if p(s("abstract-en")){lead([Abstract:],s("abstract-en"),font:en)}
  if meta.keywords_en_list.len()>0{lead([Key Words:],meta.keywords_en_list.join("; "),font:en)}
  if p(f("jel")){lead([JEL Classification:],f("jel"),font:en)}
 }
}
