#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let title=m("title")
  let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(x=>x!="")}
  let serif=zh-serif+latin-serif
  let tx(x,z:12pt,f:serif,b:false)=text(x,size:z,font:f,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let actual(k)=if blind{""}else{m(k)}
  let date(k)=if has(actual(k)){actual(k)}else{[年　月　日]}
  let linefield(x,w:147pt)=block(width:w,stroke:(bottom:.8pt),inset:(bottom:2.5pt),mid(tx(x,z:16pt)))
  let first(k,l)=grid(columns:(87pt,1fr),align:(left+top,left+top),tx(k,z:16pt),l)
  set document(title:title,author:authors)
  set page(paper:"a4",margin:(left:89.85pt,right:40.2pt,y:72pt),header:none,footer:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(left:89.85pt,right:89.85pt,y:72pt))[
      #context{
      let cover-body(reduction:0pt,flex:false) = [
      #v(10pt)
      #flat(tx([表 3],z:10.5pt))
      #v(21pt)
      #mid(tx([泰 山 学 院],z:26pt,f:zh-sans))
      #v(39pt - 0.12 * reduction)
      #mid(tx([毕业论文（设计）任务书],z:26pt,f:zh-sans))
      #context{
        let topic=block(width:233pt,mid(tx(title,z:16pt)))
        let shrink=calc.max(0pt,measure(topic).height - 26pt)
        v(calc.max(18pt,141pt - 1.5 * shrink - .58 * reduction))
        pad(left:35.45pt)[
          #first([题　　目],linefield(title,w:184pt))
          #if shrink==0pt{
            v(8pt)
            first([],linefield([#v(12pt)],w:184pt))
          }
          #v(66pt - .3 * reduction)
          #for (k,x) in (([学　　院],m("college")),([年　　级],m("cohort")),([专　　业],m("major")),([姓　　名],authors.join("、")),([学　　号],m("student_id"))){
            first(k,linefield(x,w:184pt));v(12pt)
          }
        ]
      }
      #if flex{v(1fr)}
      #align(right,flat([
        #tx([指导教师签字],z:16pt)#h(4pt)#box(width:42pt,line(length:100%,stroke:.7pt))#linebreak()
        #tx([学生签字],z:16pt)#h(4pt)#box(width:42pt,line(length:100%,stroke:.7pt))#linebreak()
        #tx(date("signed_date"),z:16pt)
      ]))
      #v(8pt)
      ]
      let h=measure(block(width:415.58pt,above:0pt,below:0pt,cover-body())).height
      cover-body(reduction:calc.min(125pt,calc.max(0pt,h - 695pt + 2pt)),flex:true)
      }
    ]
  }
  let section-k(k)=mid({set par(leading:16pt,spacing:16pt);tx(k)})
  let bibl=s("bibliography")
  let notes=s("appendix")
  let requirements={
    s("body")
    if has(notes){parbreak();notes}
  }
  let reading={
    if has(m("materials")){m("materials");parbreak()}
    if has(bibl){render-bib(bibl,size:12pt,leading:6pt,entry-spacing:6pt)}
  }
  let percent-progress=[
    #set par(leading:19pt,spacing:19pt)
    1. 调研、收集资料务必于 #date("collect_by") 前完成。#parbreak()
    2. 写作初稿务必于 #date("draft_by") 前完成。#parbreak()
    3. 修改、定稿、打印务必于 #date("print_by") 前完成。
  ]
  let due=[
    任务书下达于 #date("assigned_date")。任务完成后，#date("deliver_by") 前按照规定格式打印交至学院，评阅完成后提交毕业论文（设计）答辩委员会。
  ]
  [
    #set par(first-line-indent:(amount:24pt,all:true),leading:9pt,spacing:9pt)
    你的毕业论文（设计）开题报告已通过，现将毕业论文（设计）工作任务下达给你，#linebreak()
    请按照要求认真完成。主要内容如下：
  ]
  v(11pt)
  let area(it,h)=context{
    let box-content=block(width:100%,breakable:true,above:0pt,below:0pt,it)
    let filled=measure(block(width:390pt,it)).height
    box-content
    v(calc.max(0pt,h - filled))
  }
  set table.cell(breakable:true)
  table(columns:(62.95pt,1fr),
    inset:(x:5.5pt,y:4pt),stroke:.5pt,align:(center+horizon,left+horizon),
    section-k([题 目]),area(flat(title),22.3pt),
    section-k([基#linebreak()本#linebreak()要#linebreak()求]),area(requirements,141pt),
    section-k([应收#linebreak()集的#linebreak()资料#linebreak()及主#linebreak()要参#linebreak()考文#linebreak()献]),area(reading,288pt),
    section-k([进度#linebreak()安排]),area(percent-progress,85.5pt),
    mid([本毕业论#linebreak()文（设#linebreak()计）完成#linebreak()期限]),area(due,57.5pt),
  )
}
