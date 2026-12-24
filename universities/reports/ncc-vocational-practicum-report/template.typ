#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let blind=meta.at("is_blind",default:false)==true
  let m(k)=meta.at(k,default:none)
  let p(k)=if m(k)==none{[]}else{m(k)}
  let private(k)=if blind{[]}else{p(k)}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],none,"")
  let names=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:""))}
  let title=p("title")
  let br()=pagebreak(weak:true)
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let key(x)=text(x,font:zh-sans,weight:"bold")
  let linefield(k,v)=grid(columns:(95pt,1fr),column-gutter:4pt,plain(key(k)),block(width:100%,inset:(bottom:3pt),stroke:(bottom:0.5pt),plain(v)))
  let cell(x,..args)=table.cell(..args,plain(x))
  let bar=0.5pt
  let across(x)=table.cell(colspan:3,plain(x))
  let ctl(k,lines,h)=table.cell(align:center+horizon,block(height:h)[
    #align(center+horizon)[
      #stack(dir:ttb,spacing:27pt,..lines.map(t=>mid(key(t))))
    ]
  ])
  let sec(lines,h,v,writing:true)=table(columns:(87.1pt,1fr),stroke:bar,inset:5pt,ctl("",lines,h),if writing {table.cell(align:left+top,v)} else {v})
  set document(title:title,author:names)
  set page(width:195mm,height:270mm,margin:(left:25mm,right:22mm,top:25mm,bottom:25mm),header:none,footer:none)
  set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:6.6pt,spacing:6.6pt,first-line-indent:0pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  if not blind {
    page[
      #v(31pt)
      #mid(image("cover-wordmark.png",width:389.3pt))
      #v(59pt)
      #mid(text([实验实训报告本],font:zh-sans,size:42pt,weight:"bold"))
      #context {
        let fields(course,who,major,num)=align(left,block(width:353pt,inset:(left:35.8pt))[
          #set text(size:18pt)
          #set par(leading:10pt,spacing:10pt)
          #linefield([课程名称：],course)
          #v(4pt)
          #linefield([学生姓名：],who)
          #v(4pt)
          #linefield([专业班级：],major)
          #v(4pt)
          #linefield([学　　号：],num)
        ])
        let actual=fields(p("course"),names.join("、"),private("major_class"),private("student_id"))
        let extra=calc.max(0pt,measure(actual,width:353pt).height - measure(fields([],[],[],[]),width:353pt).height)
        v(calc.max(24pt,202pt - extra))
        actual
      }
      #v(26pt)
      #mid(text(size:15pt,if has(p("term")){p("term")}else{key([20　- 20　 学年第　学期])}))
    ]
  }
  v(17pt)
  mid(text([实验实训报告],font:zh-sans,weight:"bold",size:18pt))
  v(32pt)
  if not blind {
    pad(left:30pt,grid(columns:(168pt,1fr),plain([#key([授课教师：])#private("lecturer")]),plain([#key([实验实训指导教师：])#private("instructor")])))
    v(4pt)
  }
  table(columns:(87.1pt,70.9pt,65.25pt,1fr),stroke:bar,align:left+horizon,inset:5pt,
    ctl("",([项目名称],),29pt),across(title),
    ctl("",([时　　间],),29pt),across(if has(p("lab_time")){p("lab_time")}else{[20　年　月　日（星期　）　第　节]}),
    ctl("",([分组情况],),29pt),cell([#p("group_size") #key([人/组])]),cell(key([小组成员]),align:center+horizon),cell(private("members")),
    ctl("",([实验实训],[内容]),68.5pt),table.cell(colspan:3,align:left+top,plain(s("content"))),
    ctl("",([实验实训],[目的与要求]),115.2pt),table.cell(colspan:3,align:left+top,plain(s("objectives"))),
    ctl("",([所用仪器],[设备/软件]),68.5pt),table.cell(colspan:3,align:left+top,plain(s("resources"))))
  br()
  sec(([实验实训],[步骤及],[（数据）记录]),209.5pt,[
    #if has(s("abstract")) {plain([摘要：#s("abstract")]);parbreak()}
    #if has(s("abstract-en")) {plain([Abstract: #s("abstract-en")]);parbreak()}
    #s("body")
    #metadata(none) <ncc-first-record-end>
  ])
  context {
    let end=query(<ncc-first-record-end>).first().location().position().y
    if end + 342pt > 245mm {br()}
  }
  sec(([实验实训],[步骤及],[（数据）记录]),322.8pt,s("records"))
  br()
  let assessment = [
    #s("analysis")
    #if has(s("bibliography")) {
      v(9pt)
      plain(text([参考文献],weight:"bold"))
      render-bib(s("bibliography"),size:10.5pt)
    }
    #if has(s("appendix")) {
      v(9pt)
      plain(text([附录],weight:"bold"))
      s("appendix")
    }
  ]
  if not has(s("analysis")) and not has(s("appendix")) and not has(s("bibliography")) {
    block(breakable:false,sec(([实验实训],[结果分析],[及体会]),188.85pt,assessment))
  } else { sec(([实验实训],[结果分析],[及体会]),188.85pt,assessment) }
  if not blind {
    block(breakable:false,sec(([教师评分],),76.3pt,pad(left:126pt)[#v(38pt)#key([教师签名：])],writing:false))
  }
}
