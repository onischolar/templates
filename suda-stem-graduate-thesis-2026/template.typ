
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let doctoral=g("doctoral")==true
  let prof=not doctoral and g("professional")==true
  let equiv=not doctoral and not prof and g("equivalency")==true
  let degree=if doctoral{"博士"}else{"硕士"}
  let cat=if prof{"（专业学位）"}else{"（学术学位）"}
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(x:27.5mm,top:33mm,bottom:27mm))
  let new()=pagebreak(weak:true)
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:18pt,font:sans,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);body})
  let under(value)=block(width:100%,inset:(bottom:3pt,top:1pt),stroke:(bottom:.45pt),cen(value,n:14pt,font:face))
  let fields(rows)=align(center,grid(columns:(33mm,88mm),row-gutter:6pt,column-gutter:3pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,size:14pt,font:face),under(v))).flatten()))
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#a.first()章]}else{numbering("1.1",..a)}
  }
  let phase(loc)={
    let start=query(<suda-grad-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let footer=context cen(counter(page).display(phase(here())),n:9pt,font:latin-serif)
  let header=context {
    set par(spacing:0pt)
    let hs=query(heading.where(level:1))
    let h=hs.find(x=>x.location().page()==here().page())
    let h=if h==none{hs.filter(x=>x.location().page() < here().page()).at(-1,default:none)}else{h}
    let h=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    let odd=calc.odd(counter(page).get().first())
    set text(font:face,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,justify:false)
    grid(columns:(1fr,1fr),column-gutter:5pt,align:(left+top,right+top),if odd{meta.title}else{h},if odd{h}else{meta.title})
    v(1pt);line(length:100%,stroke:.5pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let title-sheet(inner:false)={
    if not blind{
      if inner{
        set par(first-line-indent:0pt,justify:false)
        grid(columns:(1fr,1fr),[学校代码：10285],[学　号：#g("student_id")])
        v(15pt)
      }else{align(center,image("suda-wordmark.png",width:70mm));v(10pt)}
    }
    if equiv{cen([同等学力人员],n:22pt,font:sans,w:"bold")}
    cen(degree+"学位论文",n:26pt,font:sans,w:"bold")
    cen(cat,n:18pt,font:face,w:"bold")
    if not blind and not inner{v(10pt);align(center,image("suda-emblem.png",width:30mm))}
    v(1.2fr)
    cen(meta.title,n:22pt,font:sans,w:"bold")
    if g("title_en")!=""{v(7pt);cen(g("title_en"),n:18pt,font:latin-serif,w:"bold")}
    v(1fr)
    if blind{
      fields((("申请人学号",g("review_student_id")),("专业名称",g("major")),
        ("研究方向",g("research")),("论文关键词",meta.keywords_list.join("；"))))
    }else{
      fields((("研究生姓名",names.join("、")),("指导教师姓名",g("advisor")),("专业名称",g("major")),
        ("研究方向",g("research")),("所在院部",g("college")),("论文提交日期",g("date"))))
    }
    v(.8fr)
  }
  if blind{
    leaf({
      cen([关于学位论文双盲评审的说明],n:18pt,font:sans,w:"bold");v(14pt)
      [尊敬的论文评阅专家：]
      par(if doctoral{[为适应新时代研究生培养和学位授予工作，根据《深化新时代教育评价改革总体方案》（中发〔2020〕19号）、《关于破除科技评价中“唯论文”不良导向的若干措施（试行）》（国科发监〔2020〕37号）、《关于规范高等学校SCI论文相关指标使用树立正确评价导向的若干意见》（教科技〔2020〕2号）、《关于破除高校哲学社会科学研究评价中“唯论文”不良导向的若干意见》（教社科〔2020〕3号）、《国务院学位委员会 教育部关于进一步严格规范学位与研究生教育质量管理的若干意见》（学位〔2020〕19 号）等文件精神，自2022年9月起我校送审的学位论文中将不再体现研究生攻读学位期间的科研成果信息。我们恳请评阅专家在评阅过程中更多关注到学位论文本身的质量水平，从论文选题、文献综述、研究成果、专业水平、论文写作等多个方面对论文进行公正客观的综合评价，从而推动我校研究生培养质量不断提高。]}else{[为适应新时代研究生培养和学位授予工作，根据《深化新时代教育评价改革总体方案》（中发〔2020〕19号）、《关于破除科技评价中“唯论文”不良导向的若干措施（试行）》（国科发监〔2020〕37号）、《关于规范高等学校SCI论文相关指标使用树立正确评价导向的若干意见》（教科技〔2020〕2号）、《关于破除高校哲学社会科学研究评价中“唯论文”不良导向的若干意见》（教社科〔2020〕3号）、《国务院学位委员会 教育部关于进一步严格规范学位与研究生教育质量管理的若干意见》（学位〔2020〕19 号）等文件精神，自2022年9月起我校送审的学位论文中将不再体现研究生攻读学位期间的科研成果信息。我们恳请评阅专家在评阅过程中更多关注到学位论文本身的质量水平，从论文选题、研究水平、文本写作等多个方面对论文进行公正客观的综合评价，从而推动我校研究生培养质量不断提高。]})
      par([非常感谢您的评审，祝工作顺利！])
    })
  }
  leaf(title-sheet())
  if not blind{
    leaf(title-sheet(inner:true))
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([苏州大学学位论文独创性声明],n:18pt,font:sans,w:"bold");v(10pt)
      [本人郑重声明：所提交的学位论文是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含其他个人或集体已经发表或撰写过的研究成果，也不含为获得苏州大学或其它教育机构的学位证书而使用过的材料。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人承担本声明的法律责任。]
      v(11pt);[论文作者签名：　　　　　日　期：]
      v(19pt);cen([苏州大学学位论文使用授权声明],n:18pt,font:sans,w:"bold");v(10pt)
      [本人完全了解苏州大学关于收集、保存和使用学位论文的规定，即：学位论文著作权归属苏州大学。本学位论文电子文档的内容和纸质论文的内容相一致。苏州大学有权向国家图书馆、中国社科院文献信息情报中心、中国科学技术信息研究所（含万方数据电子出版社）、中国学术期刊（光盘版）电子杂志社送交本学位论文的复印件和电子文档，允许论文被查阅和借阅，可以采用影印、缩印或其他复制手段保存和汇编学位论文，可以将学位论文的全部或部分内容编入有关数据库进行检索。]
      v(10pt);[本学位论文属　涉密论文□　 在 #g("restricted_year") 年 #g("restricted_month") 月解密后适用本规定。]
      par([　　　　　　　非涉密论文□])
      v(12pt);[论文作者签名：　　　　　日　期：];par([导 师 签 名：　　　　　 日　期：])
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:if n < 3{sans}else{face},size:(18pt,14pt,12pt,12pt).at(n - 1,default:12pt),weight:if n>=3{"bold"}else{"regular"})
    set par(first-line-indent:(amount:if n>=4{2em}else{0pt},all:true),leading:6pt,justify:n>=4)
    align(if n==1 or (false and n==2){center}else{left},block(
      above:(18pt,9pt,5.4pt,0pt).at(n - 1,default:0pt),below:(18pt,9pt,5.4pt,0pt).at(n - 1,default:0pt),sticky:true,
      if n < 4{it}else{context{let p=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))};[#h(2em)#p#if p!=[]{h(.5em)}#it.body]}}))
  }
  let section(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x,sep)=if x.len()>0{
    v(18pt);block({set par(first-line-indent:0pt);strong(t);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:footer,footer-descent:7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    cen(meta.title,n:18pt)
    heading([摘要],numbering:none);slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new();set text(font:latin-serif,lang:"en")
    cen(g("title_en"),n:18pt,font:latin-serif,w:"bold")
    let h=heading([ABSTRACT],numbering:none)
    show heading:it=>cen(it,n:18pt,font:latin-serif,w:"bold")
    v(12pt);h;v(12pt)
    slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,"; ")
  }
  new()
  set page(footer:none)
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:face,weight:if it.level==1{"bold"}else{"regular"})
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(phase(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    section([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    if g("catalogs")==true{
      section([图清单],outline(title:none,target:figure.where(kind:image)),listed:false)
      section([表清单],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  if "symbols" in slots{section([主要符号对照表],slots.symbols,listed:false)}
  new();set page(header:header,header-ascent:7mm,footer:footer,footer-descent:7mm)
  counter(page).update(1);[#metadata(none)<suda-grad-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,font:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context{
    let token=("suda-table-start",f.location());show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{let anchor=query(metadata).find(x=>x.value==token);
if anchor!=none and here().page()>anchor.location().page() and f.caption!=none and f.numbering!=none{cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #split-caption(f.caption.body).first()（续）],n:10.5pt);
v(4pt)}})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children,
          table.hline(stroke:1pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0;let k=if appendix{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()};let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func();if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)#linebreak()#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A1",1,k));set math.equation(numbering:k=>[(#numbering("A1",1,k))]);q}}
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  let page-token=regex("^\\s*([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\s*$")
  show super: it=>{
    show regex("\\[[0-9][0-9,:– -]*\\]"): item=>{
      let chunks=item.text.slice(1,-1).split(",")
      if not chunks.any(x=>x.match(page-token)!=none){item}else{
        chunks.map(x=>{
          let hit=x.match(page-token)
          if hit==none{[\[#x\]]}else{
            let m=hit.captures
            [\[#m.first()\]#m.last()]
          }
        }).join([,])
      }
    }
    it
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading(depth:1,[]),)+xs},appendix:true)
  }
  if not blind{
    if "publications" in slots{section([攻读学位期间取得的研究成果],slots.publications)}
    if "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
    if g("defense_pdf")!=""{
      new()
      {show heading:it=>box(width:0pt,height:0pt);heading([答辩委员会决议],numbering:none)}
      place(top+left,dx:-27.5mm,dy:-33mm,image("/"+g("defense_pdf"),page:1,width:210mm,height:297mm,fit:"contain"))
      v(1pt)
    }else if "defense-resolution" in slots{section([答辩委员会决议],slots.at("defense-resolution"))}
  }
}
