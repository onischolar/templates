#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let innovation=m("competition_track")=="科技创新类"
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let base=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let lead=3pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:20mm,y:25mm),header:none,footer:align(center,context text(counter(page).display("1"),font:latin-serif,size:10.5pt)))
  set text(font:base,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading: set block(above:lead,below:lead)
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show figure.caption: set text(font:base,size:10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let label(title,centred:false)=block(width:100%,above:15pt,below:lead,sticky:true,
    align(if centred {center} else {left},text(title,font:hei,weight:"bold")))
  {
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    let suffix=if innovation {"作品说明书"}else{"设计说明书"}
    align(center,text(if meta.title.ends-with("说明书"){meta.title}else{meta.title+suffix},font:hei,size:16pt,weight:"bold"))
    align(center,[（#if innovation {"科技创新类"} else {"创意设计类"}）])
    if not meta.is_blind {
      if names.len()>0 {align(center,[设计者：#names.map(name=>box(name)).join([，])])}
      if m("advisers")!="" {align(center,[指导教师：#m("advisers")])}
      if m("institution")!="" {align(center,[（#m("institution")）])}
    }
  }
  if "abstract" in slots {
    label(if innovation {[摘要]} else {[作品内容简介]},centred:not innovation)
    slots.abstract
    if meta.keywords_list.len()>0 {
      parbreak();text([关键词：],font:hei,weight:"bold");meta.keywords_list.join("；")
    }
    if innovation and m("clc")!="" {parbreak();[中图分类号：#m("clc")]}
    if not innovation and not meta.is_blind and m("contact")!="" {parbreak();m("contact")}
    v(15pt)
  }
  slots.body
  if innovation and "conclusion" in slots {{
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[结束语] }; section-content
  }}
  if slots.bibliography not in (none,[]) {label([参考文献],centred:true);render-bib(slots.bibliography)}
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
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  if innovation and "appendix" in slots {render-appendix(slots.appendix, bare:{heading(numbering:none,outlined:false)[附录]})}
}
