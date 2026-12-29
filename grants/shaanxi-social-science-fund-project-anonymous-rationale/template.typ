#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k)=slots.at(k,default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let keys=("rationale","body","research-methods","innovation","outcomes","research-basis","bibliography")
  let names=("选题依据","研究内容","思路方法","创新之处","预期成果","研究基础","参考文献")
  let blank=not keys.any(k=>has(sl(k)))
  let variant=if meta.at("project_type",default:"annual")=="young" {"青年"} else {"年度"}
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:60.8pt,right:46.5pt,top:72pt,bottom:72pt),
    foreground:pdf.artifact(place(top+left,dy:781.4pt,block(width:210mm,context align(center,move(dx:7.2pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first()+1))))))))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:10.05pt,spacing:10.05pt,justify:true)
  let prose(c)={
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:14.05pt,below:10.05pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(62.2pt)
  block(width:100%,height:31.65pt,above:0pt,below:0pt,sticky:true,
    align(center,text(font:zh-serif,weight:"bold",size:18pt,top-edge:18pt)[2026 年陕西省社会科学基金#(variant)项目课题论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.4pt,top:9.45pt,bottom:7.95pt),
    stroke:.5pt,text(font:zh-sans,size:15pt,top-edge:15pt)[课题名称：#meta.title])
  let number(i)=str(i+1)+(if i in (0,1,5) {". "}else{"．"})+strong("["+names.at(i)+"]")
  let line(v,x,y)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(v)))
  let summary = [
    #line(strong[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。本表],24pt,22.05pt)
    #line(strong[与《申请书》表二内容一致，总字数不超过 6000 字。],0pt,29.9pt)
  ]
  let narrative={
    summary
    if blank {
      line([#number(0) 国内外相关研究的学术史梳理及研究动态（略写）；本课题相对于已有研究],16.7pt,22.05pt)
      line([的独到学术价值和应用价值等。],0pt,22.05pt)
      line([#number(1) 本课题的研究对象、总体框架、重点难点、主要目标等。],16.7pt,22.05pt)
      line([#number(2) 本课题研究的基本思路、具体研究方法、研究计划及其可行性等。],16.7pt,22.05pt)
      line([#number(3) 在学术思想、学术观点、研究方法等方面的特色和创新。],16.7pt,22.05pt)
      line([#number(4) 成果形式、使用去向及预期社会效益等（略写）。],16.7pt,22.05pt)
      line([#number(5) 课题负责人前期与本项目有关的研究成果、核心观点（限填 10 项）。],16.7pt,22.05pt)
      line([#number(6) 开展本课题研究的主要中外参考文献（限填 15 项）。],16.7pt,12pt)
    } else {
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        let lim=if i==5 {[（限填 10 项）]} else if i==6 {[（限填 15 项）]} else {[]}
        block(above:0pt,below:10.05pt,sticky:has(val),pad(left:16.7pt,number(i)+lim))
        if has(val) {if k=="bibliography" {render-bib(val)}else{prose(val)}}
      }
    }
  }
  block(width:100%,height:if blank {450.8pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.4pt,top:if blank {5.85pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),narrative)
  let note(v,x,h:19.3pt)=block(width:100%,height:h,above:0pt,below:0pt,pad(left:x,text(v)))
  v(5.25pt)
  block(breakable:false,pad(left:35.7pt,right:17.5pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:8.8pt,spacing:8.8pt,justify:true)
    #if blank {
      note([说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评],21pt)
      note([资格。2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成],0pt)
      note([果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、]],0pt)
      note([#strong[刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成],0pt)
      note([果等不能作为前期成果填写。申请人的前期成果不列入参考文献。3.正文请用合适字号行距排],0pt)
      note([版，各级标题可用黑体字。],0pt,h:10.5pt)
    } else {
      par(first-line-indent:(amount:21pt,all:true),[
        说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。3.正文请用合适字号行距排版，各级标题可用黑体字。
      ])
    }
  ]))
}
