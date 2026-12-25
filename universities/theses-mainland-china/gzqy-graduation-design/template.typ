#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  let value(k)={let v=meta.at(k,default:none);if v==none{""}else{str(v)}}
  let blind=meta.is_blind
  let visible(k)=if blind{""}else{value(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let song=zh-serif
  let en=latin-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let margins=(top:25mm,bottom:25mm,left:30mm,right:25mm)
  let sheet=(paper:"a4",margin:margins,header:none)
  let leaf(c,margin:margins)=page(paper:"a4",header:none,margin:margin,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let ctr(c,s:15pt,font:hei,weight:"bold")=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    text(c,font:font,size:s,weight:weight)
  }))
  let under(c)=block(width:100%,stroke:(bottom:.8pt),inset:(bottom:4pt),align(center,c))
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  set text(font:song,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  let yr=if value("year")==""{[　　]}else{value("year")}
  let mo=if value("month")==""{[　]}else{value("month")}
  leaf({
    v(2fr)
    ctr([贵州轻工职业技术学院],weight:"regular")
    v(.5em);ctr([#yr 届毕业设计],weight:"regular")
    v(3em);ctr(meta.title,s:26pt)
    v(5em)
    set text(font:hei,size:16pt)
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    let fields=(("学科专业：",value("major")),("指导老师：",visible("advisor")),("学生学号：",visible("student_id")),("学生姓名：",names.join("、")))
    align(center,block(width:119mm,grid(columns:(34mm,1fr),row-gutter:19.2pt,align:left+horizon,
      ..fields.map(((label,v))=>(label,under(text(v)))).flatten())))
    v(3fr)
    ctr([中国﹒贵州﹒贵阳],s:14pt,weight:"regular")
    v(.3em);ctr([#yr 年 #mo 月],s:14pt,weight:"regular")
    v(1fr)
  },margin:(..margins,bottom:20mm))
  let fmt(..n)={let x=n.pos();if x.len()==1{[第#x.first()章]}else{numbering("1.1",..x)}}
  set heading(numbering:fmt)
  show heading:it=>context{
    let d=it.level
    let num=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    if d==1{new()}
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if d==1{center}else{left},block(sticky:true,above:if d==1{6pt}else{5pt},below:if d==1{6pt}else{8pt},
      text([#num#it.body],font:hei,weight:"bold",size:(15pt,14pt,12pt).at(d - 1,default:12pt))))
  }
  show outline.entry:it=>link(it.element.location(),block(width:100%,spacing:5pt,{
    let s=(14pt,12pt,10.5pt).at(it.level - 1,default:10.5pt)
    set text(font:song,size:s)
    set par(first-line-indent:0pt,justify:false)
    [#h((it.level - 1)*2em)#it.prefix()#if it.prefix() not in (none,[]){h(.5em)}#it.body()#h(.35em)#box(width:1fr,repeat[.])#h(.35em)#it.page()]
  }))
  set page(..sheet,footer:none,numbering:none)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  if "abstract" in slots{
    ctr([摘#h(1em)要],s:14pt)
    v(.5em);slots.abstract
    if meta.keywords_list.len()>0{
      v(1em);par(first-line-indent:0pt,[#text(font:hei,weight:"bold",[关键词])：#meta.keywords_list.join("；")])
    }
    new()
  }
  if "abstract-en" in slots{
    set text(font:en,lang:"en")
    ctr([Abstract],s:14pt,font:en)
    v(.5em);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(1em);par(first-line-indent:0pt,[*Keywords*: #meta.keywords_en_list.join("; ")])
    }
    new()
  }
  ctr([目#h(1em)录]);v(1em);outline(title:none,depth:3)
  new()
  let footer=context align(center,text(counter(page).display("1"),font:en,size:10.5pt))
  set page(..sheet,footer:footer,numbering:"1")
  counter(page).update(1)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:song)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show table:set text(size:10.5pt,font:song)
  show table:set par(first-line-indent:0pt,justify:false)
  set footnote.entry(indent:0pt,gap:3pt)
  show footnote.entry:set text(size:9pt,font:song)
  show footnote.entry:set par(first-line-indent:0pt,justify:false)
  let section(t,c)={heading(t,numbering:none);c}
  slots.body
  let bib=slots.at("bibliography",default:none)
  if bib not in ([],none){section([参考文献],render-bib(bib,size:10.5pt,leading:5pt,entry-spacing:3pt))}
  if not blind and "acknowledgements" in slots{section([致#h(1em)谢],slots.acknowledgements)}
  if "appendix" in slots{section([附录],{
    let nodes=if slots.appendix.func()==[].func(){slots.appendix.children}else{(slots.appendix,)}
    for x in nodes{
      if x.func()==heading{tagged-h(x,heading(x.body,level:calc.max(2,x.depth),outlined:false,numbering:none))}else{x}
    }
  })}
  if not blind{
    new()
    if value("signed_declaration")!=""{oni-embed-pdf-pages(value("signed_declaration"),pages:(1,))}
    else{leaf({
      let fld(w)=box(width:w,stroke:(bottom:.8pt),inset:(bottom:4pt),[])
      let date=[日期：#fld(3em)年#fld(2em)月#fld(2em)日]
      set text(font:song,size:14pt)
      set par(leading:5.5pt,spacing:0pt)
      ctr([原 创 性 声 明],s:16pt)
      v(1em)
      par([本人郑重声明：所呈交的毕业设计（论文），是本人在指导教师的指导下，独立进行研究所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的科研成果。对本文的研究在做出重要贡献的个人和集体，均已在文中以明确方式标明。本人在导师指导下所完成的毕业设计（论文）及相关作品，知识产权归属贵州轻工职业技术学院。本人完全意识到本声明的法律责任由本人承担。])
      v(2.5em)
      set par(first-line-indent:0pt,justify:false)
      align(right,[作者签名：#fld(8em)#h(2em)#date#h(1em)])
      v(3.1em)
      ctr([关于毕业设计（论文）使用授权的声明],s:16pt);v(1em)
      par(first-line-indent:(amount:2em,all:true),justify:true,[本人完全了解贵州轻工职业技术学院有关保留、使用毕业设计（论文）的规定，同意学校保留或向国家有关部门或机构送交毕业设计（论文）的复印件和电子版，允许毕业设计（论文）被查阅和借阅；本人授权贵州轻工职业技术学院可以将本论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存毕业设计（论文）和汇编本论文。])
      v(1em)
      [本毕业设计（论文）属于：];v(.5em)
      [#h(2em)保#h(1em)密（#h(2em)），在#fld(2.5em)年解密后适用授权。];v(.2em)
      [#h(2em)不保密（#h(2em)）];v(.3em)
      [(请在以上相应方框内打"√")];v(2.2em)
      grid(columns:(1fr,1fr),row-gutter:1.5em,[作者签名：#fld(6em)],[导师签名：#fld(6em)],[],date)
    })}
  }
}
