#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:none)
  let get(k,private:false)=if m(k)==none or (private and meta.is_blind){""}else{str(m(k))}
  let s(k)=slots.at(k,default:[])
  let by=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let font=(..zh-sans,..latin-serif).dedup()
  let tx(x,z:12pt,b:false)=text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if b{"bold"}else{"regular"},x)
  let mid(x)=align(center,x)
  let flex(x,n,a:center+horizon)=grid(columns:(1fr,0pt),align:a,x,box(width:0pt,height:n))
  let blank-check=box(width:8pt,height:8pt,baseline:1pt,stroke:.55pt)
  let fill-check=box(width:8pt,height:8pt,baseline:1pt,stroke:.55pt,[#place(center+horizon,text(size:7pt,[✓]))])
  let cols=(89.55pt,116.25pt,101.7pt,118.45pt)
  set document(title:meta.title,author:by)
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,x:84.7pt),header-ascent:16.9pt,footer-descent:15pt,
    header:align(bottom,line(length:100%,stroke:.5pt)),footer:context mid(tx([第 #counter(page).get().first() 页 共 #counter(page).final().first() 页],z:9pt)))
  set text(font:font,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  let body={
    s("body")
    if slots.bibliography not in (none,[]){
      block(sticky:true,tx([参考文献],b:true))
      {set par(first-line-indent:0pt,leading:7pt,spacing:7pt);slots.at("bib_manual",default:none)}
      if s("bib_entries").len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:7pt,entry-spacing:7pt)}
    }
    s("appendix")
  }
  v(8.9pt)
  mid(tx([上海交通大学心理学院《学术报告与研讨会》课程],z:15pt,b:true))
  v(6.2pt)
  mid(tx([报告记录表],z:15pt,b:true))
  v(6.1pt)
  let band(x,n)=table.cell(colspan:4,fill:rgb("#d8d8d8"),flex(tx(x,b:true),n))
  let label(x)=flex(x,28.35pt)
  let degree=get("degree")
  let value(x)=table.cell(align:left+horizon,x)
  let big(l,x,min-height)=(
    table.cell(align:center+horizon,inset:(x:4pt,y:0pt),breakable:true,tx(l,b:true)),
    table.cell(colspan:3,align:left+top,breakable:true,inset:(x:5.4pt,y:5.5pt),
      layout(size=>block(breakable:true,width:100%)[
        #x
        #let extra=min-height - 11pt - measure(block(width:size.width,x)).height
        #if extra>0pt {v(extra)}
      ])),
  )
  let report=[（可从报告背景、报告核心内容、研究方法、主要观点等角度进行分点记录）]
  let reflection=[（包括报告过程中与报告人的互动、提问内容等，若无，可记录个人心得体会或结论）]
  let comments=if get("reflection")==""{[]}else{get("reflection")}
  let reflection-content=[#reflection#if comments!=[]{parbreak();comments}]
  let mark=table.cell(rowspan:2,align:center+horizon,tx([院系审核意见],b:true))
  let checkrow=table.cell(colspan:3,align:center+horizon,flex([#blank-check#h(2pt)已完成#h(20pt)#blank-check#h(2pt)未完成],32.7pt))
  let sign=table.cell(colspan:3,align:left+top,inset:(x:5.4pt,y:5.5pt),[
    备注：
    #v(111pt)
    #align(right,block(width:120pt,above:0pt,below:0pt,breakable:false,align(center)[审核人签字：#linebreak()（教务处公章）#linebreak()年　月　日]))
  ])
  layout(size=>{
  let room=measure(block(width:325.6pt,reflection-content)).height < 138pt
  let reserve=if room{(table.cell(colspan:1,stroke:(top:none),[]),table.cell(colspan:3,stroke:(top:none),box(width:0pt,height:83.8pt)))}else{()}
  block(above:0pt,below:0pt,table(columns:cols,stroke:.5pt,inset:(x:5.4pt,top:0pt,bottom:7pt),align:center+horizon,
    band([基本信息],28.35pt),
    label([姓名]),value(by.join("、")),[学号],value(get("student_id",private:true)),
    label([专业名称]),value(get("major",private:true)),[学生类别],
    value([#if degree=="master" and not meta.is_blind {fill-check}else{blank-check}#h(2pt)硕士生#h(5pt)#if degree=="doctor" and not meta.is_blind {fill-check}else{blank-check}#h(2pt)博士生]),
    label([报告主题]),value(meta.title),[报告人],value(get("speaker")),
    label([报告时间]),value(get("event_date")),[报告地点],value(get("venue")),
    band([报告记录],31.2pt),
    ..big([报告主要内容],[#report#parbreak()#body],313.7pt),
    ..big([心得体会],reflection-content,221.4pt),
    ..reserve,
  ))
  block(above:0pt,below:0pt,breakable:false,table(columns:cols,stroke:.5pt,inset:(x:5.4pt,top:0pt,bottom:7pt),align:center+horizon,mark,checkrow,sign))
  })
  v(13pt)
  pad(left:16pt,tx([注：总字数不少于 800 字。]))
}
