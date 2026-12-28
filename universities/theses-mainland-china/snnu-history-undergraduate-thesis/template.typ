#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(top:36mm,bottom:25mm,left:30mm,right:30mm))
  let c(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{c(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let f=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let weak()=pagebreak(weak:true)
  let root(x)=x.func()==heading and x.depth==1
  let nodes(d)=if d.func()==[].func(){d.children}else{(d,)}
  let has(k)=k in slots and slots.at(k)!=[]
  let centered(x,n:16pt,ft:hei,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
    text([#x],font:ft,size:n,weight:w)
  })
  let fol(form)=context align(center,text(counter(page).display(form),font:latin-serif,size:9pt))
  let labels(..a)={
    let s=a.pos();let n=s.last()
    if s.len()==1{[#numbering("一",n)、#h(.5em)]}
    else if s.len()==2{[（#numbering("一",n)）#h(.5em)]}
    else if s.len()==3{[#n#h(.5em)]}
    else if s.len()==4{[（#n）#h(.5em)]}
    else{[#numbering("a",n)）#h(.5em)]}
  }
  let sect(t,ft:hei,listed:true,gap:36pt)={
    show heading:it=>block(width:100%,sticky:true,above:54pt,below:gap,centered(it.body,ft:ft))
    heading(t,numbering:none,outlined:listed)
  }
  let circles="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  set document(title:meta.title,author:authors)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,justify:true,spacing:6pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    v(28mm);centered([陕西师范大学],n:25pt)
    v(12mm);centered([本科毕业论文（设计）],n:23pt)
    v(1fr);centered(meta.title);v(1fr)
    let cells=(([作者单位：],p("college")),([学生姓名：],authors.join("、")),([班　　级：],p("class_group")),
      ([学　　号：],p("student_id")),([指导教师：],p("advisor")))
    align(center,block(width:88%,grid(columns:(87pt,1fr),align:left+top,row-gutter:12pt,
      ..cells.map(((label,value))=>(text(label,font:zh-kai,size:14pt),block(width:100%,stroke:(bottom:.5pt),
        inset:(left:3pt,right:3pt,bottom:3pt),centered(value,n:14pt,ft:zh-kai,w:"regular")))).flatten())))
    v(26mm)
  })
  set page(..sheet,header:none,footer:fol("I"),footer-descent:5mm,numbering:none)
  let seq=nodes(slots.body)
  let front=not blind or has("abstract") or has("abstract-en") or seq.any(root)
  if front{counter(page).update(1)}
  if not blind{
    if c("signed_declaration")!=""{
      page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,{
        image("/"+c("signed_declaration"),page:1,width:100%,height:100%,fit:"contain")
        place(bottom+center,dy:-20mm,context text(counter(page).display("I"),font:latin-serif,size:9pt))
      })
    }else{
      sect([独创性声明],listed:false,gap:20pt)
      if has("declaration"){slots.declaration}
      v(26pt);align(right,[学生签名：　　　　　　日期：　　　　　])
      sect([关于论文使用授权的说明],listed:false,gap:20pt)
      if has("authorization"){slots.authorization}
      v(26pt);align(right,[学生签名：　　　　　　日期：　　　　　])
    }
    weak()
  }
  if has("abstract"){
    sect([摘　　要],listed:false)
    slots.abstract
    if meta.keywords_list.len()>0{
      v(12pt);align(left,{set par(first-line-indent:0pt);text([关键词：],font:hei,weight:"bold");meta.keywords_list.join("，")})
    }
    weak()
  }
  if has("abstract-en"){
    {set text(font:latin-serif)
    sect([Abstract],ft:latin-serif,listed:false)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{
      let cap(s)=if s.len()==0{s}else{upper(s.clusters().first())+lower(s.clusters().slice(1).join(""))}
      v(12pt);align(left,{set par(first-line-indent:0pt);strong[Key words: ];meta.keywords_en_list.map(cap).join(", ")})
    }}
    weak()
  }
  set heading(numbering:labels)
  if seq.any(root){
    sect([目　　录],listed:false)
    show outline.entry:it=>block({
      set par(first-line-indent:0pt,justify:false)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context counter(page).at(it.element.location()).first()
      ]))
    })
    outline(title:none,depth:3,indent:1em)
    weak()
  }
  set page(..sheet,header:none,footer:fol("1"),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  show heading:it=>{
    let k=it.level
    let n=if k==1{16pt}else if k==2{15pt}else if k==3{14pt}else{12pt}
    set text(font:hei,size:n,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
    align(if k==1{center}else{left},block(sticky:true,above:if k==1{54pt}else if k==2{27pt}else{18pt},below:if k==1{36pt}else if k==2{27pt}else{18pt},it))
  }
  set figure.caption(separator:h(.65em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set table(align:center+horizon,stroke:none,inset:(x:4pt,y:4pt))
  show table:set text(font:f,size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:3pt)
  show figure.where(kind:table):fl=>{
    let tb=nodes(fl.body).find(x=>x.func()==table)
    let natural=tb!=none and not tb.children.any(x=>x.func()==table.hline)
    show figure.caption.where(kind:table):it=>if not natural{it}
    show table:it=>{
      let hd=it.children.at(0,default:none)
      if natural and hd!=none and hd.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hd.children.len()
        let cap=if fl.caption==none{()}else{(table.cell(colspan:n,inset:(top:4pt,bottom:5pt),context
          text([表#numbering(fl.numbering,..counter(figure.where(kind:table)).at(fl.location()))#h(.65em)#fl.caption.body],font:hei,size:12pt,weight:"bold")),)}
        table(columns:(1fr,)*n,table.header(..cap,table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    block(breakable:true,above:9pt,below:9pt,fl)
  }
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:f,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let layout(xs,appendix:false)={
    let chapter=0
    let first=if appendix{xs.position(root)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        if chapter>0{weak()}
        chapter+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      let j=calc.max(1,chapter)
      let fmt=if appendix{"附录 1-1"}else{"1-1"}
      set figure(numbering:i=>numbering(fmt,j,i))
      set math.equation(numbering:i=>[(#numbering(fmt,j,i))])
      if appendix and root(x){
        let prefix=if idx==first{xs.slice(0,idx)}else{()}

        let a=heading([附录 #j　#x.body],numbering:none)
        let l=x.at("label",default:none)
        if l==none{a}else{[#a#l]};prefix.join()
      }else{x}
    }
  }
  layout(seq)
  if slots.bibliography!=none and slots.bibliography!=[]{
    weak();sect([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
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
  if has("appendix"){pagebreak(weak:true);render-appendix(slots.appendix)}
  if not blind and has("acknowledgements"){weak();sect([致　　谢]);slots.acknowledgements}
}
