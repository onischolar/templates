#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let fa=zh-fangsong
  let sheet=(paper:"a4",margin:(left:30mm,right:20mm,top:30mm,bottom:25mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:22pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(leading:l - n,spacing:l - n,first-line-indent:i,justify:false)
    c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  let np()=pagebreak(weak:true)
  let leaf(c)=page(..sheet,c)
  let blank(v)=if v==""{[]}else{v}
  let line-field(c,n:55mm)=block(width:n,stroke:(bottom:.5pt),below:0pt,inset:(bottom:2pt),paint(c,n:14pt,l:19pt))
  let form-fields(rows,w:112mm,gap:13pt)=align(center,grid(columns:(auto,w),align:(left+bottom,left+bottom),
    column-gutter:5mm,row-gutter:gap,..rows.map(((label,value))=>(paint(label,n:14pt,l:19pt),line-field(value,n:w))).flatten()))
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:22pt - 12pt,spacing:22pt - 12pt,justify:true)
  leaf({
    v(23pt);ce([湖南工商大学],n:42pt,f:kai,w:"bold",l:50pt)
    v(7pt);ce([高等学历继续教育本科毕业生学士学位论文],n:20pt,f:hei,w:"bold",l:29pt)
    v(26pt);align(center,image("school-emblem.png",width:49mm));v(35pt)
    form-fields((([论文题目],meta.title),([姓　　名],names.join("、")),([学号（考籍号）],p("student_id")),
      ([专　　业],g("major")),([通讯地址],p("postal")),([邮　　箱],p("email")),([联系电话],p("mobile")),([教 学 点],p("campus"))),
      w:97mm,gap:7pt)
    v(30pt);ce(p("date"),n:14pt,f:face,l:18pt)
  })

  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header=ce([湖南工商大学高等学历继续教育本科毕业生学士学位论文],n:9pt,l:14pt)
  let folio(n)=ce(n,n:9pt,l:14pt)
  let front-foot=none
  let front-sheet=(..sheet,header:none,footer:front-foot,header-ascent:8mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio([第 #counter(page).display("1") 页 共 #(counter(page).final().first()) 页]),header-ascent:8mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    if a.len()==2 and a.last()<=10{str.from-unicode(12831+a.last())}else{numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(12pt,12pt,12pt,12pt).at(v - 1)
    let font=(hei,hei,face,face).at(v - 1)
    let weight=if v<=2{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(6pt,6pt,6pt,6pt).at(v - 1),below:(6pt,6pt,6pt,6pt).at(v - 1),sticky:true,
      if v==1 and false{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      ce(if en{[ABSTRACT]}else{[内容摘要]},n:14pt,f:if en{latin-serif}else{hei},w:"bold",l:22pt)
      v(22pt)
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{
        v(22pt);ce(if en{[KEY WORDS]}else{[关键词]},n:14pt,f:if en{latin-serif}else{hei},w:"bold",l:22pt)
        v(22pt);kw.join(if en{"; "}else{"；"})
      }

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目  录],n:16pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:22pt - 12pt,spacing:22pt - 12pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  make-toc();abstract(false);abstract(true)
  np()
  set page(..body-sheet)
  counter(page).update(1)
  ce(meta.title,n:16pt,f:hei,w:"bold",l:22pt);v(22pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show footnote.entry:set text(size:9pt,font:face)
  show table:t=>{
    set text(size:10.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,inset:(x:3pt,y:4pt),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  slots.body
  let chapter(c)={np();heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:22pt - 12pt,entry-spacing:22pt - 12pt)
  }
  let acknowledgements()=if not blind and q("acknowledgements")!=[]{
    chapter([致  谢]);slots.acknowledgements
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
  let appendix()=if q("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(q("appendix"), bare:{chapter([附录])})}
  refs();appendix();acknowledgements()
}
