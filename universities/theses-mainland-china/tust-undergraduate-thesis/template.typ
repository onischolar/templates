#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let g(k)=str(meta.at(k,default:""))
  let opt(k)=meta.at(k,default:false)==true
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let hide(k)=if blind{""}else{g(k)}
  let humanities=g("discipline")=="humanities"
  let foreign=g("discipline")=="foreign"
  let thesis=opt("thesis")
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let en=latin-serif
  let fang=zh-fangsong
  let zh-k=zh-kai
  let sheet=(paper:"a4",margin:(top:25mm,bottom:20mm,left:30mm,right:20mm))
  let new()=pagebreak(weak:true)
  let children(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.has("text"){str(c.text)}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  let centertext(c,size:15pt,font:black,weight:"bold",lead:6pt)=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let under(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.6pt),align(center,c))
  let leaf(c,fill:none)=page(..sheet,fill:fill,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let fields(pairs,columns:(30mm,1fr),gutter:11pt)=grid(columns:columns,align:left+horizon,row-gutter:gutter,
    ..pairs.map(((a,b))=>(a,under(b))).flatten())
  let date=g("completion")
  let letters=meta.title.clusters().len()
  let compact=letters>35 or g("subtitle").clusters().len()>24 or hide("advisor").clusters().len()>24 or hide("school").clusters().len()>19
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    v(if compact{11mm}else{17mm})
    if not blind{
      align(center,image("assets/wordmark.png",width:115mm,height:20mm,fit:"contain"))
      v(4mm);align(center,image("assets/emblem.png",width:25mm,height:25mm,fit:"contain"))
    }else{v(49mm)}
    v(if compact{5mm}else{8mm})
    centertext(text(if thesis{"本科毕业论文"}else{"本科毕业设计"},tracking:7pt),font:fang,size:22pt)
    v(if compact{8mm}else{16mm})
    centertext(meta.title,size:if letters>50{18pt}else if letters>35{22pt}else{26pt},lead:6.5pt)
    if g("subtitle")!=""{v(5pt);centertext(g("subtitle"),size:if compact{18pt}else{24pt})}
    v(if compact{6mm}else{16mm})
    let rows=(( "学院名称：",hide("school")),("专业名称：",g("major")))
    if g("major_code")!=""{rows.push(("专业代码：",g("major_code")))}
    if g("research")!=""{rows.push(("研究方向：",g("research")))}
    rows+=(( "年　　级：",hide("grade")),("学　　号：",text(font:en,hide("student_id"))),
      ("学生姓名：",authors.join("、")),("指导教师：",hide("advisor")))
    text(size:16pt,font:fang,fields(rows,gutter:if compact{7pt}else{11pt}))
    v(1fr);centertext(date,size:16pt,font:face,weight:"regular");v(13mm)
  },fill:if opt("cover_color") and not blind{if thesis{rgb(75%,82%,61%)}else{rgb(53%,76.5%,80.4%)}}else{none})
  leaf({
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    align(right,text(size:10.5pt,[学校代码　10057#linebreak()密级　#if g("secrecy")==""{[公开]}else{g("secrecy")}]))
    v(53mm)
    centertext(meta.title,font:fang,size:22pt,lead:9pt)
    if g("subtitle")!=""{centertext(g("subtitle"),font:fang,size:20pt)}
    v(5pt);centertext(g("title_en"),font:en,size:22pt,lead:9pt)
    v(1fr)
    let entries=(( "作　　者：",authors.join("、")),("指导老师：",hide("advisor")),
      ("申请学位：",g("degree")),("培养单位：",hide("school")),("学科专业：",g("major")),("研究方向：",g("research")))
    text(size:14pt,font:fang,grid(columns:(25mm,1fr,25mm,1fr),column-gutter:4pt,row-gutter:14pt,align:left+horizon,
      ..entries.map(((a,b))=>(a,under(b))).flatten()))
    if g("major_code")!=""{v(12pt);text(font:fang,size:14pt,fields((("专业代码：",g("major_code")),),columns:(25mm,40mm)))}
    v(35mm);centertext(date,size:16pt,font:face,weight:"regular");v(21mm)
  })
  let task=()
  let body=()
  let take=false
  for it in children(slots.body){
    if it.func()==heading and it.depth==1{
      take=("任务书","毕业设计（论文）任务书").contains(plain(it.body))
      if not take{body.push(it)}
    }else if take{task.push(it)}else{body.push(it)}
  }
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(19mm);centertext([天津科技大学],size:16pt);v(10pt);centertext([学位论文原创性声明],size:16pt);v(15pt)
      par([本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全知晓本声明的法律后果由本人承担。])
      v(15pt);align(left,[学位论文作者签名：#h(1fr)日期：　　年　月　日])
      v(24mm);centertext([天津科技大学],size:16pt);v(10pt);centertext([学位论文使用授权书],size:16pt);v(15pt)
      par([本人同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。])
      par([本学位论文属于：　□ 公开论文#linebreak()□ 内部论文，保密 □ 1年／□ 2年／□ 3年，过保密期后适用本授权书。#linebreak()□ 秘密论文，保密　　　年（不超过10年），过保密期后适用本授权书。#linebreak()□ 机密论文，保密　　　年（不超过20年），过保密期后适用本授权书。])
      v(30pt)
      grid(columns:(1fr,1fr),row-gutter:8pt,[学位论文作者签名：],[指导教师签名：],[日期：　年　月　日],[日期：　年　月　日])
    })}
    if g("task_pdf")!=""{let n=calc.max(1,int(meta.at("task_pages",default:1)));oni-embed-pdf-pages(g("task_pdf"),pages:range(1,n+1))}
    else{leaf({
      set text(size:12pt,font:fang);set par(first-line-indent:0pt,leading:12pt,spacing:5pt,justify:false)
      v(15pt);centertext([天津科技大学本科毕业设计（论文）任务书],size:16pt);v(12pt)
      align(center,[#g("school")　#g("major") 专业]);v(6pt)
      fields((("学生学号：",g("student_id")),("学生姓名：",authors.join("、")),("指导教师姓名：",g("advisor")),
        ("完成期限：",g("task_period"))),columns:(30mm,1fr),gutter:5pt)
      v(12pt);fields((("一、题目名称：",meta.title),),columns:(31mm,1fr))
      v(12pt);[二、设计（论文）内容及要求：];v(6pt)
      if task.len()>0{
        show heading:it=>block(sticky:true,text(it.body,weight:"bold"))
        task.join()
      }else{for i in range(7){v(16pt);line(length:100%,stroke:.4pt)}}
      v(20pt);align(right,[指导教师签字：　　　　　　　　　#linebreak()填写日期：　　年　月　日])
    })}
  }
  let head-title=[天津科技大学本科毕业设计（论文）]
  let footer(form)=context align(center,text(counter(page).display(form),font:en,size:10.5pt))
  let level-prefix(..ns)={
    let a=ns.pos();let n=a.last();let d=a.len()
    if humanities{
      if d==1{[#numbering("一",n)、]}else if d==2{[（#numbering("一",n)）]}else if d==3{[#n．]}else{[（#n）]}
    }else if d==1{[#n]}else if d<=3{numbering("1.1",..a)}else if d==4{[（#n）]}else{numbering("①",n)}
  }
  set heading(numbering:level-prefix)
  show heading:it=>context{
    let d=it.level
    let s=if humanities{(16pt,14pt,12pt).at(d - 1,default:12pt)}else{(15pt,14pt,12pt).at(d - 1,default:12pt)}
    let numbered=it.numbering!=none
    let ns=counter(heading).at(it.location())
    let marker=if not numbered{[]}else if not humanities and d==1 and it.numbering==level-prefix{[第 #ns.first() 章#h(1em)]}else{
      [#numbering(it.numbering,..ns)#h(if humanities{0pt}else{1em})]
    }
    let above=if d==1{40pt}else{(24pt,12pt).at(d - 2,default:6pt)}
    let below=if d==1{20pt}else{6pt}
    set par(first-line-indent:0pt,leading:20pt - s,justify:false)
    align(if d==1{center}else{left},block(sticky:true,above:above,below:below,
      text([#if humanities and d>1{h(2em)}#marker#it.body],font:if humanities or d>=4{face}else{black},
        size:s,weight:if d>=4{"regular"}else{"bold"})))
  }
  let note-number(n)=context{
    let notes=query(footnote).filter(it=>it.has("body"))
    let item=notes.at(n - 1,default:none)
    if item==none{numbering("①",n)}else{
      numbering("①",notes.slice(0,n).filter(it=>it.location().page()==item.location().page()).len())
    }
  }
  set footnote(numbering:note-number)
  show footnote.entry:set text(size:9pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
  set footnote.entry(indent:0pt,gap:2pt)
  show footnote.entry:it=>{
    let loc=it.note.location()
    let n=counter(footnote).at(loc).first()
    [#link(loc,note-number(n))#h(1em)#it.note.body]
  }
  let summary(english,c,keys)={
    v(21pt)
    centertext(if english{[ABSTRACT]}else{[摘　　要]},font:if english{latin-sans}else{black},size:15pt)
    v(19pt)
    set text(font:if english{en}else{face},lang:if english{"en"}else{"zh"})
    c
    if keys.len()>0{v(20pt);par(first-line-indent:0pt,[#strong(if english{[Key Words: ]}else{[关键词：]})#keys.join(if english{"; "}else{"；"})])}
  }
  set page(..sheet,header:none,footer:footer("I"),numbering:"I",footer-descent:2.3mm)
  counter(page).update(1)
  if "abstract" in slots{summary(false,slots.abstract,meta.keywords_list);new()}
  if "abstract-en" in slots{summary(true,slots.at("abstract-en"),meta.keywords_en_list);new()}
  v(20pt);centertext([目　　录],font:face,size:18pt);v(19pt)
  show outline.entry:it=>link(it.element.location(),block(spacing:7pt,par(first-line-indent:0pt,leading:7pt,[
    #set text(font:if foreign{en}else{face},size:if it.level==1 and not foreign{14pt}else{12pt},
      weight:if it.level==1{"bold"}else{"regular"})
    #if it.level>1{h(2em)}#it.prefix()#if it.prefix() not in (none,[]){h(.4em)}#it.body()
    #h(.35em)#box(width:1fr,repeat[·])#h(.35em)#it.page()
  ])))
  outline(title:none,depth:2)
  new()
  let header=if blind{none}else{
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center,text(head-title,font:face,size:10.5pt)))
  }
  set page(..sheet,header:header,header-ascent:27%,footer:footer("1"),numbering:"1",footer-descent:2.3mm)
  counter(page).update(1)
  let app=counter("tust-app")
  let chapter=counter("tust-chapter")
  let local(n,loc,eq:false)={
    let a=app.at(loc).first()
    if a>0{numbering(if eq{"A-1"}else{"A.1"},a,n)}else if humanities{str(n)}else{numbering("1.1",chapter.at(loc).first(),n)}
  }
  let fnum(n)=local(n,here())
  show figure.where(kind:image):set figure(numbering:fnum,supplement:[图])
  show figure.where(kind:table):set figure(numbering:fnum,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:black,size:11pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure:set block(spacing:10pt)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>context{
      if plain(b.body).match(regex("^\\([a-z]\\)"))==none{b}else{
        let loc=f.location()
        let n=local(counter(figure.where(kind:image)).at(loc).first(),loc)
        block(above:.35em,text(size:10.5pt,[
          #show regex("^\\([a-z]\\)"):x=>if humanities{[图 #n#x.text.at(1)]}else{[图 #n #x]}
          #b.body
        ]))
      }
    }
    f
  }
  show figure.where(kind:table):f=>{
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(x=>x.func()==table.hline or x.func()==table.footer){
        let loc=f.location()
        let row=table.cell(x:0,colspan:it.columns.len(),inset:0pt,context if here().page()>loc.page(){
          let n=local(counter(figure.where(kind:table)).at(loc).first(),loc)
          block(below:6pt,align(center,text([续表 #n#h(1em)#f.caption.body],font:black,size:11pt)))
        })
        table(columns:it.columns,align:center+horizon,inset:(x:6pt,y:3pt),stroke:none,
          table.header(row,table.hline(stroke:1.5pt),..hdr.children,table.hline(stroke:1pt)),..it.children.slice(1),
          table.footer(table.hline(stroke:1.5pt)))
      }else{it}
    }
    f
  }
  show table:set text(font:face,size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show math.equation.where(block:true):set math.equation(numbering:n=>[(式#local(n,here(),eq:true))],number-align:right,supplement:none)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let first=true
  let plain-top=("引论","导论","绪论","引言","结语","结论","结论与展望","Introduction","Conclusion")
  for it in body{
    if it.func()==heading and it.depth==1{
      if not first and not humanities{new()}
      if plain-top.contains(plain(it.body)){labelled-heading(it,heading(it.body,numbering:none))}
      else{chapter.step();if not humanities{reset()};it}
      first=false
    }else{it}
  }
  let finish(t,c)={new();heading(t,numbering:none);c}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){finish([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:8.5pt))}
  if not blind and "acknowledgements" in slots{finish([致谢],slots.acknowledgements)}
  if "appendix" in slots{
    let a=0
    let sec=children(slots.appendix)
    let root(x)=x.func()==heading and x.depth==1
    let k=sec.position(root)
    let prefix=if k==none{()}else{sec.slice(0,k)}
    if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
    if k==none{
      new();a=1;app.update(a);reset();counter(heading).update((a,));heading([附录 A],numbering:none)
    }
    for x in sec.slice(if k==none{0}else{k}){
      if root(x){
        a+=1;new();app.update(a);reset();counter(heading).update((a,));labelled-heading(x,heading([附录 #numbering("A",a)　#x.body],numbering:none))
        if a==1{prefix.join()}
      }else if x.func()==heading{labelled-heading(x,heading(x.body,level:x.depth,numbering:(..ns)=>numbering("A.1",..ns.pos())))}else{x}
    }
  }
}
