#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let blind=meta.at("is_blind",default:false)==true
  let m(k)=meta.at(k,default:none)
  let p(k)=if m(k)==none{[]}else{m(k)}
  let priv(k)=if blind{[]}else{p(k)}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],none,"")
  let names=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:""))}
  let title=p("title")
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let caption(t,sz)=text(t,font:zh-sans,weight:"regular",size:sz)
  let band(label,body,reserve:0pt) = block(width:100%,breakable:true,stroke:0.5pt,inset:(x:8pt,y:5pt))[
    #block(sticky:true,plain(caption(label,16pt)))
    #table(columns:(0pt,1fr),inset:0pt,stroke:none,block(height:reserve),table.cell(align:left+top,body))
  ]
  let normal(k)=caption(k,14pt)
  set document(title:title,author:names)
  set page(columns:2,paper:"a3",flipped:true,margin:(x:127.6pt,y:99.25pt),header:none,footer:none)
  set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:0.88em,bottom-edge:-0.12em)
  set par(leading:3.6pt,spacing:3.6pt,first-line-indent:0pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set columns(gutter:21.2pt)
  [
    #block(width:100%,stroke:0.5pt,inset:(x:8pt,y:4pt))[
      #v(22pt)
      #mid(caption([武 汉 工 商 学 院],26pt))
      #v(46pt)
      #mid(caption([实验报告],26pt))
      #if not blind {
        v(29pt)
        grid(columns:(156pt,175pt,1fr),gutter:4pt,[#caption([学院　],16pt)#priv("school")],[#caption([专业　],16pt)#priv("major")],caption([成绩　],16pt))
      }
    ]
    #table(columns:(120.75pt,92pt,68.95pt,1fr),stroke:0.5pt,align:left+horizon,inset:(x:5.5pt,y:8.5pt),
      normal([课程名称]),table.cell(colspan:3,p("course")),
      normal([实验名称]),table.cell(colspan:3,title),
      ..if blind{(
        normal([实验日期]),table.cell(colspan:3,p("lab_date"))
      )}else{(
        normal([姓名]),names.join("、"),normal([学号]),priv("student_id"),
        normal([班级]),priv("class_name"),normal([小组成员]),priv("members"),
        normal([实验日期]),p("lab_date"),normal([指导教师]),priv("teacher")
      )})
    #band([1.实验目的],s("purpose"),reserve:101pt)
    #band([2.实验原理],s("principle"),reserve:101pt)
    #colbreak(weak:true)
    #band([3.实验设备仪器],s("instruments"),reserve:73pt)
    #colbreak(weak:true)
    #band([4.实验方法、步骤、现象、数据],[
      #if has(s("abstract")) {plain([摘要：#s("abstract")]);parbreak()}
      #if has(s("abstract-en")) {plain([Abstract: #s("abstract-en")]);parbreak()}
      #s("body")
     ],reserve:1215pt)
    #colbreak(weak:true)
    #band([5.实验总结、归纳、分析、体会],[
      #s("summary")
      #if has(s("bibliography")) {
        v(9pt)
        mid(text([参考文献],weight:"bold"))
        render-bib(s("bibliography"),size:10.5pt)
      }
      #if has(s("appendix")) {
        v(9pt)
        mid(text([附录],weight:"bold"))
        s("appendix")
      }
    ],reserve:580pt)
  ]
}
