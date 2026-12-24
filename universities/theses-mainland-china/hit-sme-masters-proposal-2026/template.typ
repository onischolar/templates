#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let song = latin-serif + zh-serif
  let black = latin-serif.slice(0, 2) + zh-sans
  let blind = meta.is_blind
  let g(k) = {let v=meta.at(k,default:""); if v==none {""} else {v}}
  let priv(k) = if blind {""} else {g(k)}
  let n = if blind {()} else {meta.authors.map(a => a.name)}
  let s(k) = slots.at(k,default:[])
  let mode = if g("work_type") == "practice" {[实践成果]} else {[学位论文]}
  set document(title:meta.title,author:n)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  let f(c,k:12pt,b:false,font:song)=text(c,size:k,weight:if b {"bold"}else{"regular"},font:font,top-edge:k,bottom-edge:0pt)
  let centerline(c,k:16pt,b:true,font:black)=align(center,f(c,k:k,b:b,font:font))
  page(paper:"a4",margin:0pt,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    place(top+center,dy:151.4pt,centerline([哈尔滨工业大学],k:18pt))
    place(top+center,dy:226.5pt,centerline([硕士学位开题报告],k:24pt))
    place(top+left,dx:71pt,dy:307.4pt,grid(columns:(82pt,375pt),align:top+left,f([题 目：],k:18pt,b:true,font:black),f(meta.title,k:18pt,b:true,font:black)))
    place(top+center,dy:359pt,centerline([（#mode）]))
    let field(x)=block(height:51.45pt,f(x,k:16pt,b:true,font:black))
    let val(x)=context {let body=block(width:182pt,align(left,f(x,k:16pt)));block(width:182pt,height:calc.max(20.6pt,measure(body,width:182pt).height+2.2pt),stroke:(bottom:.5pt),inset:(bottom:2.2pt),align(bottom+left,body))}
    place(top+left,dx:134pt,dy:400.7pt,grid(columns:(148pt,182pt),rows:(auto,)*6,align:(top+left,top+left),
      field([学　　院（部）]),val(g("school")),
      field([学科/专业学位类别]),val(g("discipline")),
      field([导　　　　师]),val(priv("advisor")),
      field([研　 究　 生]),val(n.join("、")),
      field([学　　　　号]),val(priv("student_id")),
      field([开题报告日期]),val(g("proposal_date")),
    ))
    place(top+center,dy:766.8pt,centerline([研究生院制],k:16pt))
  })
  let sheet=(paper:"a4",margin:(left:70.9pt,right:70.9pt,top:70.9pt,bottom:62.35pt),header:none,footer:none)
  set page(..sheet)
  let next()=pagebreak(weak:true)
  let para(c, i:0pt)=block(width:100%,above:0pt,below:9pt,pad(left:i,c))
  let h2(c)=block(width:100%,above:6pt,below:10pt,sticky:true,f(c,b:true,font:black))
  centerline([说　　明],k:18pt)
  v(16pt)
  {
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:true)
    para([填写说明：封面（学位论文/实践成果）选择其一，另一项删除。])
    h2([一、开题报告应包括下列主要内容：])
    para([目录],i:12pt)
    para([1．课题来源及研究目的和意义],i:12pt)
    para([1.1．课题的来源],i:28pt)
    para([1.2．课题研究目的和意义（不少于500字）],i:28pt)
    para([2．国内外研究现状及分析],i:12pt)
    para([2.1．国外研究现状],i:28pt)
    para([2.2．国内研究现状],i:28pt)
    para([（注意对所引用文献的准确标注）],i:28pt)
    para([2.3．国内外文献综述的简析（不少于500字）],i:28pt)
    para([（综合评述：国内外研究取得的成果，存在的不足或有待深入研究的问题）],i:28pt)
    para([3．主要内容及方案（不少于1500字）],i:12pt)
    para([（撰写宜使用将来时态，切忌将论文目录直接作为主要内容，要突出本人研究内容）],i:12pt)
    para([4．预期达到的目标],i:12pt)
    para([5．已完成的学术研究/实践工作（根据课题情况选择）],i:12pt)
    para([（详细撰写目前已进行的学术研究或者实践工作的内容和完成情况）],i:12pt)
    para([6．进度安排（建议从进入课题时间开始）],i:12pt)
    para([7．为完成课题所需的条件],i:12pt)
    para([8．研究过程中可能遇到的问题以及解决的措施],i:12pt)
    para([9．参考文献],i:12pt)
    h2([二、对开题报告的要求])
    para([1．开题报告的字数应在5000字以上；],i:12pt)
    para([2．参考文献应在30篇以上，其中外文文献应不少于三分之一，且应有近两年的参考文献，参考文献以高水平期刊、会议文章、行业标准、国家规范等为主。本学科的基础和专业课教材不应列为参考文献。],i:12pt)
    h2([三、材料存档])
    para([开题报告进行后，此报告同《硕士学位论文开题报告评议结果》存各学院（部）研究生秘书处，以备研究生院及所属学院进行检查。])
    h2([四、字体、字号及其他规定])
    para([报告中所用中文字体（除各级标题外）为宋体，各级标题用黑体；论文中所用数字、英文为新罗马字体。])
    para([节标题　小3号字，建议段前0.5行，段后0.5行；])
    para([条标题　4号字，建议段前0.5行，段后0.5行；])
    para([款、项标题　小4号字，建议段前0行，段后0行；])
    para([正文　小4号字，建议段前0行，段后0行，每页约33行。报告不要设置页眉。])
    h2([五、层次代号及说明])
    table(columns:(50pt,145pt,1fr),inset:5pt,stroke:.55pt,align:(center+horizon,left+top,left+top),
      [层次名称],[示例],[说明],
      [节],[1　□□…□],table.cell(rowspan:3,[题序顶格书写，阐述内容另起一段。]),
      [条],[1.1　□□…□],[款],[1.1.1　□□…□],
      [项],[（1）□□…□],[题序空4个半角字符书写，内容空4个半角字符接排。],
    )
    h2([六、参考文献类型标注形式])
    para([参考文献、资料标注采用顺序编码制，著录格式应遵照《信息与文献　参考文献著录规则》（GB/T 7714—2015）的要求。参考文献及电子文献载体标志代码、著录细则见学位论文规范附录5。常用类型为图书、期刊论文、学术会议、学位论文、电子文献和报告。])
  }
  next()
  let nums(..a)={
    let v=a.pos()
    if v.len()>=4 {[（#v.last()）]}else{numbering("1.1",..v)}
  }
  set heading(numbering:nums)
  show heading: hd=>context {
    let v=counter(heading).at(hd.location())
    let label=if hd.numbering==none {hd.body}else{[#numbering(hd.numbering,..v)#h(0.7em)#hd.body]}
    let size=if hd.level==1 {15pt}else if hd.level==2 {14pt}else{12pt}
    block(width:100%,above:if hd.level < 3 {10.5pt}else{8pt},below:if hd.level < 3 {10.5pt}else{8pt},sticky:true,
      pad(left:if hd.level >= 4 {2em}else{0pt},f(label,k:size,b:true,font:black)))
  }
  if s("body")!=[] {
    centerline([目　录],k:16pt)
    v(13pt)
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
    outline(title:none,depth:3,indent:18pt)
    next()
  }
  let footer=context align(center,f(counter(page).display(),k:10.5pt))
  set page(..sheet,footer:footer,numbering:"1",footer-descent:2pt)
  counter(page).update(1)
  show footnote.entry: it=>pad(bottom:12pt,it)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  s("body")
  if s("bibliography") not in ([],none) {
    heading([参考文献],level:1)
    render-bib(s("bibliography"),size:12pt,leading:9pt,entry-spacing:9pt)
  }
}
