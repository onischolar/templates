#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=if names.len()==0{""}else{names.join("、")}
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let fang=zh-fangsong
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm))
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let new()=pagebreak(weak:true)
  let cen(x,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text(x,font:f,size:n,weight:w)
  })
  let scheme=if str(g("numbering_scheme")) in ("1","2","3"){int(g("numbering_scheme"))}else{4}
  let num(..ax)={
    let a=ax.pos();let l=a.len();let i=a.last();let c=numbering("一",i)
    if scheme==4{numbering("1.1",..a)}
    else if scheme==1{
      if l==1{[#c、]}else if l==2{[（#c）]}else if l==3{[#i．]}else if l==4{[（#i）]}else{numbering("1.1",..a.slice(3))}
    }else if scheme==2{
      if l==1{[第#(c)章]}else if l==2{[#c、]}else if l==3{[（#c）]}else if l==4{[#i．]}else{numbering("1.1",..a.slice(3))}
    }else{
      if l==1{[第#(c)章]}else if l==2{[第#(c)节]}else if l==3{[#c、]}else if l==4{[（#c）]}else{numbering("1.1",..a.slice(3))}
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3.5pt,spacing:3.5pt)
  leaf({
    v(60pt);cen([南方医科大学自学考试],n:22pt,f:fang,w:"regular")
    v(8pt);cen([毕业论文],n:22pt,f:fang,w:"regular")
    v(74pt)
    set text(font:fang,size:14pt)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    block(inset:(left:69pt,right:35pt),grid(columns:(69pt,1fr),column-gutter:6pt,row-gutter:17pt,align:left+top,
      ..(("姓　　名",name),("准考证号",g("exam_id")),("专　　业",g("major")),("手机号码",g("mobile")),
        ("教 学 点",g("center")),("论文标题",meta.title)).map(((a,b))=>(a,b)).flatten()))
  })
  let footer=context cen(counter(page).display("1"),n:9pt,f:face,w:"regular")
  let running=context {
    let body=query(<smu-self-body>).at(0,default:none)
    let yr=g("year")
    if body!=none and here().page()>=body.location().page(){
      cen([南方医科大学#if yr!=""{[#(yr)年]}自学考试毕业论文],n:9pt,f:face,w:"regular")
    }
  }
  set page(..sheet,header:running,header-ascent:13mm,footer:footer,footer-descent:6mm)
  counter(page).update(1)
  let special(t,visible:none,n:16pt,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,{
      [#metadata(it.location())<self-dst>]
      cen(if visible==none{t}else{visible},n:n)
    })
    heading(t)
  }
  let sections(t,body,visible:none,n:14pt)={new();special(t,visible:visible,n:n);v(10.5pt);body}
  let key(label,items,lang:"zh")=if items.len()>0{
    v(11pt);block({
      set par(first-line-indent:0pt)
      text(label,font:if lang=="zh"{sans}else{latin-serif},weight:"bold")
      text(items.join(if lang=="zh"{"； "}else{"; "}))
    })
  }
  if "abstract" in slots{
    cen([摘　要],n:18pt);v(12pt)
    set text(size:12pt);slots.abstract;key([关键词：],meta.keywords_list)
  }
  if "abstract-en" in slots{
    new();cen([ABSTRACT],n:18pt,f:latin-serif);v(12pt)
    set text(size:12pt,font:latin-serif,lang:"en")
    slots.at("abstract-en");key([Key words: ],meta.keywords_en_list,lang:"en")
  }
  new();cen([目　　录],n:18pt);v(12pt)
  show outline.entry:it=>context{
    let t=it.element.location()
    let a=query(<self-dst>).find(a=>a.value==t)
    let l=if a==none{t}else{a.location()}
    set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
    let p=it.prefix()
    link(l,block(width:100%,inset:(left:(it.level - 1)*10.5pt),[
      #if p!=none{[#p#h(.6em)]}#it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#counter(page).at(l).first()
    ]))
  }
  outline(title:none,depth:3)
  new();[#metadata(none)<smu-self-body>]
  set heading(numbering:num)
  show heading:it=>{
    let n=it.level
    set text(font:sans,size:(16pt,14pt,12pt).at(n - 1,default:10.5pt),weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    block(width:100%,above:5pt,below:if n==1{21pt}else{5pt},sticky:true,{
      [#metadata(it.location())<self-dst>]
      align(if n==1 or (n==2 and scheme==3){center}else{left},it)
    })
  }
  set figure(numbering:"1")
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>context {
    if query(figure.where(kind:image)).len()==1 and it.numbering!=none{
      align(center,block({
        it.body
        if it.caption!=none{v(3pt);cen([附图　#it.caption.body],n:9pt,f:face,w:"regular")}
      }))
    }else{it}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.45pt,align:center+horizon,inset:3.5pt)
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  for x in nodes(slots.body){if root(x){new()};x}
  if "conclusion" in slots{sections([结论],slots.conclusion,visible:[结　论],n:16pt)}
  if not blind and "acknowledgements" in slots{sections([致谢],slots.acknowledgements,visible:[致　谢])}
  if slots.bibliography!=none and slots.bibliography!=[]{
    sections([参考文献],render-bib(slots.bibliography,size:9pt,leading:3pt,entry-spacing:0pt,hanging-indent:8mm))
  }
  if "notes" in slots{sections([注释],slots.notes)}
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
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix)}
  if not blind{
    if g("statement_pdf")!=""{new();oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(60pt)
      cen([南方医科大学高等教育自学考试],n:22pt,w:"regular")
      v(8pt);cen([本科毕业论文（设计）原创保证书],n:22pt,w:"regular")
      v(53pt)
      text([本人保证所提交的毕业论文（设计）都是独立完成，如有抄袭、剽窃、雷同等现象，愿承担相应后果，接受学校的处理。],font:fang,size:16pt)
      v(118pt);block(inset:(left:189pt),{
        set par(first-line-indent:0pt,justify:false)
        set text(font:face,size:14pt)
        [专业：#g("major")];v(17pt)
        [层次：#g("level")];v(17pt)
        [签名：];v(17pt)
        [日期：]
      })
    })}
  }
}
