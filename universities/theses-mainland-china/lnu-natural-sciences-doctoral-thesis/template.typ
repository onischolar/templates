#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors.map(p=>p.name)}
  let author=if people.len()==0{""}else{people.join("、")}
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:26mm,bottom:26mm,left:29mm,right:29mm))
  let new()=pagebreak(weak:true)
  let leaf(c,fill:none)=page(..sheet,header:none,footer:none,numbering:none,fill:fill,c)
  let solo=g("single_side")==true
  let ctr(c,n:16pt,face:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    text(c,font:face,size:n,weight:w)
  })
  let field(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),ctr(x,n:14pt,face:serif,w:"regular"))
  let details(xs)=align(center,grid(columns:(34mm,75mm),align:left+horizon,column-gutter:2mm,row-gutter:10pt,
    ..xs.map(((a,b))=>(text(a,font:serif,size:14pt),field(b))).flatten()))
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{
    leaf({
      set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
      grid(columns:(1fr,auto),row-gutter:5pt,
        [分类号：#g("classification")],[学校代码：10140],
        [密　级：#if g("secrecy")==""{[公开]}else{g("secrecy")}],
        if not blind{[学　　号：#g("student_id")]})
      v(17mm)
      align(center,image("emblem.png",width:25mm));v(0pt)
      align(center,image("wordmark.png",width:63mm));v(15pt)
      ctr(text([博士学位论文],fill:rgb("#682020")),n:32pt,face:serif)
      v(2pt);ctr([DOCTORAL DISSERTATION],n:15pt,face:latin-serif)
      v(.85fr)
      details((
        ([论文题目：],meta.title),([英文题目：],g("title_en")),
        ..if blind{()}else{(([论文作者：],author),([指导教师：],g("advisor")))},
        ([专　　业：],g("major")),([学位类别：],g("degree_name")),
        ..if blind{()}else{(([培养单位：],g("department")),([完成时间：],g("finished")))},
      ))
      v(.25fr)
    },fill:rgb("#f0cd7f"))
  }
  leaf({
    v(13mm);ctr([申请辽宁大学博士学位论文],n:19pt);v(.53fr)
    ctr(meta.title,n:22pt,face:serif)
    if g("title_en")!=""{v(10pt);ctr(g("title_en"),n:16pt,face:latin-serif)}
    v(.62fr)
    details((
      ..if blind{()}else{(([作　　者：],author),([指导教师：],g("advisor")))},
      ([专　　业：],g("major")),
      ..if blind{()}else{(([答辩时间：],g("defense")),)},
    ))
    v(.6fr)
    if not blind and g("finished")!=""{ctr([#g("finished") · 中国辽宁],n:14pt,face:serif,w:"regular")}
    v(9mm)
  })
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{leaf({
      v(18pt);ctr([辽宁大学学位论文原创性声明]);v(16pt)
      [本人郑重声明：所呈交的学位论文是本人在导师的指导下独立完成的。论文中取得的研究成果除加以标注的内容外，不包含其他个人或集体已经发表或撰写过的研究成果，不包含本人为获得其他学位而使用过的成果。对本文的研究做出重要贡献的个人和集体均已在文中进行了标注，并表示谢意。本人完全意识到本声明的法律结果由本人承担。]
      v(13pt);align(right,[学位论文作者签名：　　　　　年　　月　　日]);v(28pt)
      ctr([学位论文版权使用授权书]);v(16pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交学位论文的原件、复印件和电子版，允许学位论文被查阅和借阅。本人授权辽宁大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编学位论文。同时授权中国学术期刊（光盘版）电子杂志社将本学位论文收录到《中国博士学位论文全文数据库》和《中国优秀硕士学位论文全文数据库》并通过网络向社会公众提供信息服务。学校须按照授权对学位论文进行管理，不得超越授权对学位论文进行任意处理。]
      par([保密（　），在　年后解密适用本授权书。（保密：请在括号内划“√”）]);v(17pt)
      grid(columns:(1fr,1fr),row-gutter:8pt,[授权人签名：],[指导教师签名：],[日期：　　年　月　日],[日期：　　年　月　日])
    })}
  }
  if "highlights" in slots{leaf({ctr([内容提要]);v(12pt);slots.highlights})}
  let marker(loc,k)=query(k).at(0,default:none)
  let part(p)={
    let a=marker(here(),<lnu-abs>);let b=marker(here(),<lnu-body>);let t=marker(here(),<lnu-toc>)
    if a!=none and p>=a.location().page(){("1",p - a.location().page() + 1,"abstract")}
    else if b!=none and p>=b.location().page(){("1",p - b.location().page() + 1,"body")}
    else if t!=none and p>=t.location().page(){("I",p - t.location().page() + 1,"toc")}
    else{("1",0,"")}
  }
  let folio(loc)={let (mode,n,where)=part(loc.page());if n>0{numbering(mode,n)}else{""}}
  let header=context {
    let p=here().page();let z=part(p)
    let m=query(<lnu-running>).filter(x=>x.location().page()<=p).last(default:none)
    if z.last()=="body" and m!=none{
      set text(font:zh-kai+latin-serif,size:9pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      let p-even=not solo and calc.rem(z.at(1),2)==0
      align(center,if p-even{[辽宁大学博士学位论文]}else{m.value});v(2pt);line(length:100%,stroke:.45pt)
    }
  }
  let footer=context {
    let loc=here();let z=part(loc.page());let pn=folio(loc)
    if pn!=""{
      set text(font:latin-serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      align(if not solo and calc.rem(z.at(1),2)==0{left}else{right},pn)
    }
  }
  set page(..sheet,header:header,header-ascent:7mm,footer:footer,footer-descent:5mm,numbering:none)
  [#metadata(none)<lnu-toc>]
  let hn(..p)={
    let a=p.pos()
    if a.len()==1{[第 #a.first() 章]}else{numbering("1.1",..a)}
  }
  set heading(numbering:hn)
  show heading:it=>{
    let n=it.level
    set text(font:if n>=4{serif}else{sans},size:(16pt,14pt,12pt).at(n - 1,default:12pt),weight:if n>=4{"regular"}else{"bold"})
    set par(first-line-indent:0pt,spacing:0pt,leading:7pt,justify:false)
    block(width:100%,sticky:true,above:(24pt,24pt,12pt).at(n - 1,default:12pt),below:if n==1{18pt}else{6pt},{
      [#metadata(it.location())<lnu-dst>]
      if n==1{
        let label=if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location()))　#it.body]}
        [#metadata(label)<lnu-running>]
      }
      align(if n==1{center}else{left},it)
    })
  }
  let section(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  ctr([目录]);v(12pt)
  show outline.entry:it=>context {
    let t=it.element.location();let a=query(<lnu-dst>).find(m=>m.value==t)
    let loc=if a==none{t}else{a.location()};let n=it.level;let p=it.prefix()
    set text(font:serif,size:14pt)
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    link(loc,block(width:100%,inset:(left:(n - 1)*14pt),[
      #if p!=none{[#p#h(1em)]}#it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)#folio(loc)
    ]))
  }
  outline(title:none,depth:6)
  if "symbols" in slots{section([符号说明],slots.symbols)}
  new();[#metadata(none)<lnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):it=>{show figure.caption:set text(font:sans,size:12pt,weight:"bold");it}
  show figure.where(kind:table):a=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>a.location().page() and a.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          align(left,text([续表],font:serif,size:10.5pt))
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.3pt),..h.children,table.hline(stroke:.7pt)),
          ..t.children.slice(1),table.hline(stroke:1.3pt))
      }else{t}
    }
    context if measure(a,width:145mm).height <= 240mm{block(breakable:false,a)}else{a}
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:1pt))
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show super:set text(size:12pt)
  set footnote(numbering:"1")
  set enum(numbering:(..ns)=>{
    let a=ns.pos();let k=a.last()
    if a.len()==1{[(#k)]}else if a.len()==2{[#k)]}else{numbering("①",k)}
  })
  show footnote.entry:set text(font:serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:0pt)
  show footnote.entry:set block(breakable:false)
  set math.equation(supplement:[式],number-align:right)
  let list(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let render-body(parts, appendix:false)={
    let n=0
    for x in parts{
      if chapter(x){
        new();reset();n+=1
        if appendix{
          let letter=numbering("A",n)
          let title=if x.body==[]{[附录 #letter]}else{[附录 #letter　#x.body]}
          let h=heading(title,numbering:none)
          let id=x.at("label",default:none)
          if id==none{h}else{[#h#id]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let k=calc.max(1,n)
        set heading(numbering:if appendix{(..v)=>{
          let a=v.pos()
          if a.len()>1{[附 #numbering("A",k)#numbering("1.1",..a.slice(1))]}else{none}
        }}else{hn})
        set figure(numbering:i=>numbering(if appendix{"A.1"}else{"1.1"},k,i))
        set math.equation(numbering:i=>if appendix{[(#numbering("A",k)#i)]}else{[(#numbering("1.1",k,i))]})
        x
      }
    }
  }
  render-body(list(slots.body))
  if "conclusion" in slots{section([结论],slots.conclusion)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt,hanging-indent:11mm))
  }
  if "appendix" in slots{
    let xs=list(slots.appendix)
    let k=xs.position(chapter)
    if k==none{render-body((heading(depth:1,[]),)+xs,appendix:true)}
    else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      let adjusted=xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1)
      render-body(adjusted,appendix:true)
    }
  }
  if not blind and "publications" in slots{section([攻读学位期间发表的学术论文及取得的科研成果],slots.publications)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  let abstract(c,k,eng:false)={
    let ft=if eng{latin-serif}else{serif}
    let title=if eng{g("title_en")}else{meta.title}
    heading(if eng{[Abstract]}else{[摘要]},numbering:none)
    if title!=""{ctr(title,n:14pt,face:ft);v(8pt)}
    set text(font:ft,lang:if eng{"en"}else{"zh"})
    c
    if k.len()>0{v(13pt);[
      #text(if eng{[Keywords:]}else{[关键词：]},font:ft,weight:"bold")
      #linebreak()
      #h(2em)#k.join(if eng{", "}else{"，"})
    ]}
  }
  if "abstract" in slots or "abstract-en" in slots{
    new();[#metadata(none)<lnu-abs>]
    if "abstract" in slots{abstract(slots.abstract,meta.keywords_list)}
    if "abstract-en" in slots{
      if "abstract" in slots{new()}
      abstract(slots.at("abstract-en"),meta.keywords_en_list,eng:true)
    }
  }
}
