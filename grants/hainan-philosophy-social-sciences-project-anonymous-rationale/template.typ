#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k)=slots.at(k,default:[])
  let has(v)=v != none and v != [] and v != [ ] and v != ""
  let keys=("research-context","body","previous-results","bibliography")
  let blank=not keys.any(k=>has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:71.2pt,right:74.1pt,top:96.4pt,bottom:85.05pt),
    foreground:pdf.artifact(place(top+left,dy:761.8pt,block(width:210mm,context align(center,text(font:latin-serif,size:13pt,top-edge:13pt,bottom-edge:0pt)[— #str(counter(page).get().first()+2) —])))))
  set text(font:zh-kai,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:13pt,spacing:13pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:13pt,below:13pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:38.05pt,above:0pt,below:0pt,sticky:true,
    align(center,move(dx:1.45pt,pad(top:5.2pt,text(font:zh-serif,weight:"bold",size:22pt,top-edge:22pt)[海南省哲学社会科学规划课题论证活页]))))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:8.75pt,bottom:6.95pt),
    stroke:.5pt,text(font:zh-sans,size:16pt,top-edge:16pt)[课题名称：#meta.title])
  let pline(v,x,y)=block(width:100%,height:y,above:0pt,below:0pt,pad(left:x,text(font:zh-fangsong,size:10.5pt,top-edge:10.5pt,v)))
  let content={
    if blank {
      pline([1．本课题研究现状述评，选题的价值和意义。2．本课题研究的主要内容、基本观点、研],21pt,31.2pt)
      pline([究思路、研究方法和创新之处。3．前期相关研究成果，开展本课题研究的主要参考文献。限],0pt,31.2pt)
      pline([4000 字以内。],0pt,10.5pt)
    } else {
      let names=("1．研究现状述评、选题价值和意义","2．主要内容、观点、研究思路方法和创新","3．前期相关研究成果","主要参考文献")
      for (i,k) in keys.enumerate() {
        let val=sl(k)
        block(above:0pt,below:13pt,sticky:has(val),strong(names.at(i)))
        if has(val) {if k=="bibliography" {render-bib(val)}else{val}}
      }
    }
  }
  block(width:100%,height:if blank {587.8pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    inset:(x:5.5pt,top:if blank {11.15pt}else{8pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),content)
  let heads=("1．","2．","3．","4．")
  let notes=(
    [活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。],
    [课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只能填写成果名称、成果形式（如论文、著作、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或期刊等]。与本课题研究无关的成果、承担的各类项目等不能作为前期成果填写。课题负责人和参加者的成果分开填写，合作者注明作者排序。成果名称、成果形式等须与《申请书》一致。申请人的前期研究成果不列入参考文献。],
    [凡以博士学位论文或博士后出站报告为基础申报的课题，须注明学位论文（报告）与本课题的联系与区别。],
    [本表须用 A3 纸双面印制，一般为 4 个 A4 版面。#strong[请用合适的字体字号（如小四楷体或宋体）和行距 25 磅排版。]],
  )
  if blank {
    for h in (635.4pt,636.1pt,137.7pt) {
      pagebreak(weak:true)
      v(.25pt)
      block(width:100%,height:h,above:0pt,below:0pt,stroke:.5pt)
    }
  }
  v(if blank {9.85pt}else{11pt})
  block(width:100%,above:0pt,below:0pt,breakable:false,pad(left:5.5pt,right:5.5pt,[
    #set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    #set par(leading:2.5pt,spacing:2.5pt,justify:true)
    #place(dx:0pt,dy:0pt,[说明：])
    #pad(left:31.5pt,[
      #for (i,entry) in notes.enumerate() {
        block(width:100%,above:0pt,below:0pt,[
          #place(dx:0pt,dy:0pt,heads.at(i))
          #pad(left:15.75pt,entry)
        ])
        if i < 3 {v(2.5pt)}
      }
    ])
  ]))
}
