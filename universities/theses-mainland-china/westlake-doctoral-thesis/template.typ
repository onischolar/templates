#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let zh=zh-serif+latin-serif
  let en=latin-serif+zh-serif
  let sans=zh-sans+latin-sans
  let en-sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:1.25in,y:1in))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let advance()=pagebreak(weak:true)
  let cover-leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let cen(c,s:16pt,font:sans,w:"regular")=align(center,block({
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    text(c,font:font,size:s,weight:w)
  }))
  let under-field(c)=block(width:100%,inset:(top:1pt,bottom:4pt),stroke:(bottom:.45pt),align(center,c))
  let fields(records,width:93mm,font:sans,size:16pt,cols:(25mm,1fr),gap:8pt)=align(center,block(width:width,{
    set text(font:font,size:size)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    grid(columns:cols,column-gutter:3pt,row-gutter:gap,align:left+horizon,
      ..records.map(((k,v))=>(k,under-field(v))).flatten())
  }))
  let schools=("理学院":"Science","工学院":"Engineering","生命科学学院":"Life Sciences","医学院":"Medicine")
  let body=nodes(slots.body)
  let fmt(loc)={
    let first=query(<westlake-main>).at(0,default:none)
    if first!=none and loc.page()>=first.location().page(){"1"}else{"i"}
  }
  let page-number(n,side)=context {
    set text(font:latin-serif,size:12pt)
    set par(first-line-indent:0pt,leading:0pt,justify:false)
    align(side,counter(page).display(n))
  }
  let abstract-folio=context {
    let first=query(<westlake-abstract-start>).at(0,default:none)
    if first!=none{
      let n=here().page() - first.location().page() + 1
      if n>=1{align(right,text(numbering("i",n),font:latin-serif,size:12pt))}
    }
  }
  let heading-numbers(..xs)={
    let s=xs.pos()
    if s.len()==1{[第 #s.first() 章#h(.5em)]}else{numbering("1.1",..s)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:zh,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.5pt,spacing:11.5pt,justify:true)
  for english in (false,true){
    cover-leaf({
      align(right,block(width:56mm,fields(
        if english{(("School Code:","14626"),("Student ID:",if blind{""}else{g("student_id")}))}
        else{(("单位代码：","14626"),("学　号：",if blind{""}else{g("student_id")}))},
        width:56mm,size:12pt,font:if english{en}else{zh-fangsong+en},cols:(27mm,1fr),gap:5pt)))
      v(15mm)
      align(center,image("westlake-wordmark.png",height:1.63cm))
      if english{
        v(17mm);align(center,block(width:90%,cen(g("title_en"),s:20pt,font:en-sans,w:"bold")))
        v(9mm);cen([(Degree of Doctor)],s:14pt,font:en-sans,w:"bold")
      }else{
        v(12mm);cen([博士学位论文],s:22pt,font:zh)
        v(8mm);align(center,block(width:100mm,cen(meta.title,s:26pt,font:sans)))
      }
      v(1fr)
      let rows=if english{
        (("School:",if blind{""}else{schools.at(g("school"),default:g("school_en"))}),
          ("Discipline:",g("discipline_en")),("Candidate:",if blind or g("candidate_en")==""{authors.join(", ")}else{g("candidate_en")}),
          ("Supervisor:",if blind{""}else{g("advisor_en")}))
      }else{
        (("培养单位：",if blind{""}else{g("school")}),("学　科：",g("discipline")),("研究生：",authors.join("、")),
          ("指导教师：",if blind{""}else{g("advisor")}))
      }
      fields(rows,font:if english{en-sans}else{zh},cols:if english{(32mm,1fr)}else{(31mm,1fr)})
      v(20mm)
      cen(if english{g("degree_date_en")}else{g("degree_date")},font:if english{en}else{zh})
      v(9mm)
    })
  }
  set heading(numbering:heading-numbers)
  show heading:it=>{
    let l=it.level
    set text(font:sans,size:(16pt,14pt,13pt,12pt).at(l - 1,default:12pt),weight:"regular")
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    if l==1{v(37.5pt)}
    align(if l==1{center}else{left},block(above:(0pt,18pt,15.5pt,13pt).at(l - 1,default:13pt),
      below:(30pt,15pt,13.5pt,12pt).at(l - 1,default:12pt),sticky:true,it))
  }
  show heading.where(supplement:[Westlake Abstract]):it=>box(width:0pt,height:0pt)
  let section(t,c,listed:true)={advance();heading(t,numbering:none,outlined:listed);c}
  let abstract-page(c,eng:false)={
    set text(font:if eng{en}else{zh},lang:if eng{"en"}else{"zh"})
    set par(first-line-indent:(amount:2em,all:false),leading:11.5pt)
    v(65.7pt)
    let name=if eng{[Abstract]}else{[摘要]}
    heading(name,numbering:none,supplement:[Westlake Abstract])
    [#strong(if eng{[Abstract: ]}else{[摘要：]})#c]
    let keys=if eng{meta.keywords_en_list}else{meta.keywords_list}
    if keys.len()>0{par([#strong(if eng{[Keywords: ]}else{[关键词：]})#keys.join(if eng{"; "}else{"；"})],first-line-indent:0pt)}
  }
  if "abstract" in slots or "abstract-en" in slots{
    set page(..sheet,header:abstract-folio,header-ascent:25pt,footer:none,numbering:none)
    counter(page).update(1);[#metadata(none)<westlake-abstract-start>]
    if "abstract" in slots{abstract-page(slots.abstract)}
    if "abstract-en" in slots{advance();abstract-page(slots.at("abstract-en"),eng:true)}
    advance()
  }else{counter(page).update(1)}
  set page(..sheet,header:none,footer:page-number("i",center),footer-descent:30pt,numbering:none)
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #set text(font:if it.level==1{sans}else{zh},size:12pt)
      #it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    section([目　录],outline(title:none,indent:1em,depth:3),listed:false)
  }
  advance();set page(footer:page-number("1",center))
  counter(page).update(1);[#metadata(none)<westlake-main>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:center+horizon,stroke:none,inset:(x:3pt,y:4pt))
  show table:set text(font:zh,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        table(columns:(1fr,)*n,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set math.equation(number-align:right,supplement:[式])
  show footnote.entry:set text(font:zh,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let series(xs,appendix:false)={
    let i=0
    for x in xs{
      if is-chapter(x){
        advance();i+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if appendix{
          let h=heading([附录 #numbering("A",i)#h(.6em)#text(size:0pt)[ ]#x.body],numbering:none)
          let k=x.at("label",default:none)
          if k==none{h}else{[#h#k]}
          counter(heading).update((i,0))
        }else{x}
      }else{
        let n=if appendix{numbering("A",calc.max(1,i))}else{str(calc.max(1,i))}
        set heading(numbering:if appendix{(..a)=>numbering("A.1",..a.pos())}else{heading-numbers})
        set figure(numbering:k=>[#(n)-#k])
        set math.equation(numbering:k=>[(#(n)-#k)])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:12.9pt,entry-spacing:1pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(is-chapter)
    if first==none{
      advance();heading([附录],numbering:none)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      series(xs,appendix:true)
    }else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
  if not blind and "publications" in slots{section([攻读博士学位期间取得的研究成果],slots.publications)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements,listed:false)}
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{cover-leaf({
      v(57pt);cen([西湖大学研究生学位论文独创性声明]);v(24pt)
      par([本人声明：所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果。与本人一同参与本研究工作的合作者所做的任何贡献均已在论文中作了明确的说明并表示谢意。本声明的法律结果由本人承担。])
      v(37pt)
      grid(columns:(1fr,1fr),[　学位论文作者签名：],[签字日期：])
      v(91pt);cen([西湖大学研究生学位论文版权使用授权书]);v(24pt)
      par([本学位论文作者完全了解 #underline(text([西湖大学],font:zh-kai)) 有关收藏和利用博士、硕士学位论文的规定，即：学校有权收藏、使用并向国家有关部门或机构送交论文的印刷本和电子版本；允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其它复制手段保存论文。])
      v(34pt)
      grid(columns:(1fr,1fr),row-gutter:21pt,[　学位论文作者签名：],[导师签名：],[　签字日期：],[签字日期：])
    })}
  }
}
