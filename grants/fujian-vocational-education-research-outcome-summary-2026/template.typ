#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
  let s(k,d:[])={let a=slots.at(k,default:d);if a==none{d}else{a}}
  let has(v)=v!=[] and v!="" and v!=[ ]
  let blind=m("is_blind",d:false)
  let aa=if blind {()}else{m("authors",d:()).filter(a=>a.at("name",default:"")!="")}
  let names=aa.map(x=>x.at("name",default:""))
  let lead=if aa.len()>0 {aa.first()}else{(:)}
  let unit=lead.at("affiliation_list",default:()).map(a=>a.at("name",default:"")).filter(x=>x!="").dedup().join("、")
  let fang=(..zh-fangsong,..latin-serif).dedup()
  let hei=(..zh-sans,..latin-serif).dedup()
  let title=m("title")
  let num=m("project-number")
  let year=m("project-year")
  let cls=m("project-category")
  let rank=if blind {""}else{m("academic-rank")}
  let lineup=if names.len()>1 {names.slice(1).join("、")}else{""}
  set document(title:title,author:names)
  set page(paper:"a4",margin:(left:81.65pt,right:66.9pt,top:72pt,bottom:72pt),header:none,footer-descent:22%,footer:align(left,block(inset:(left:302.75pt),text(font:latin-sans,size:9pt,context counter(page).display("1")))))
  set text(font:fang,size:16pt,top-edge:16pt,bottom-edge:0pt,lang:"zh",fill:black,overhang:false)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:21pt,all:true),justify:true)
  set heading(numbering:none)
  let base(body)={
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
    body
  }
  let group(t)=block(width:100%,sticky:true,above:12pt,below:12pt,inset:(left:21pt),base(text(font:hei,t)))
  let section(t,key,inset:0pt,head-left:21pt)={
    let body=s(key)
    block(width:100%,sticky:has(body),above:12pt,below:12pt,inset:(left:head-left),base(t))
    if has(body) {
      if inset>0pt {block(width:100%,inset:(left:inset),above:12pt,below:12pt,base(body))}
      else{body}
    }
  }
  show heading: it=>block(width:100%,sticky:true,above:12pt,below:12pt,base(it.body))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show figure.where(kind:image): it=>context{
    if it.placement==none {block(above:28pt,below:28pt,it)}
    else{set place(clearance:calc.max(28pt,place.clearance.to-absolute()));it}
  }
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  v(8.45pt)
  block(width:100%,sticky:true,below:14.4pt,base(text(font:hei,[附件4])))
  block(width:100%,sticky:true,below:12.6pt,align(center,base(text(font:(..zh-serif,..latin-serif).dedup(),size:22pt,top-edge:22pt,weight:"bold",[课题成果摘要]))))
  let clauses=()
  if names.len()>0 or year!="" or cls!="" or title!="" or (not blind and num!="") {
    let who=if names.len()==0 {[]}else{[#unit#names.first()#if rank!="" {[（#rank）]}主持完成了]}
    let y=if year!="" {[#year#text[年立项的]]}else{[]}
    clauses.push([#who#y#text[福建省]职业教育研究课题#if cls!="" {[（#cls）]}])
    if title!="" {clauses.push([课题名称：《#title》])}
    if not blind and num!="" {clauses.push([课题编号：#num])}
    if lineup!="" {clauses.push([课题组成员：#lineup])}
  }
  if clauses.len()>0 {clauses.join([，])+[。]}
  group([一、研究内容与方法])
  section([（一）研究内容],"abstract",inset:32pt,head-left:0pt)
  section([（二）研究方法],"body",inset:32pt,head-left:0pt)
  group([二、结论与对策])
  section([（一）研究结论],"findings")
  section([（二）对策建议],"recommendations")
  let entries=s("bib_entries",d:())
  if entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    group([参考文献])
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:12pt,spacing:12pt); slots.at("bib_manual", default: none)}
    if entries.len()>0 {oni-bib-default(mode:"hanging",entries:entries,leading:12pt,entry-spacing:12pt)}
  }
}
