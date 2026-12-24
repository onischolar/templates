#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))
  let sheet=(paper:"a4",margin:(x:26mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
  page(..sheet,{
    set par(first-line-indent:0pt)
    align(right,[学号：#field("student_id")])
    v(74pt)
    align(center,grid(columns:(90pt,153pt),align:center+horizon,image("seal.png",width:90pt),image("wordmark.png",width:153pt)))
    v(18pt);align(center,text([本科毕业论文（设计）],size:24pt,weight:"bold"))
    v(18pt);align(center,text([开 题 报 告],size:29pt,weight:"bold"))
    v(30pt);align(center,text([题目：#meta.title],size:16pt,weight:"bold"))
    if get("subtitle")!=""{align(center,text(get("subtitle"),size:14pt))}
    v(34pt)
    let pairs=(([二　级　学　院],[文学与传媒学院]),([专　业　班　级],field("class_name")),([学　生　姓　名],names.join("、")),([指导教师（职称）],[#field("mentor")　#field("mentor_rank")]),([提　交　时　间],field("date")))
    align(center,grid(columns:(126pt,190pt),row-gutter:12pt,align:left+horizon,
      ..pairs.map(((a,c))=>(text(a,size:14pt,weight:"bold"),align(center,text(c,size:14pt,weight:"bold")))).flatten()))
  })
  set page(..sheet)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{numbering("1.",a.last())}
    else if a.len()==2{numbering("（1）",a.last())}
    else if a.len()==3{numbering("①",a.last())}else{numbering("(a)",a.last())}
  })
  let sec(t,c)=block(width:100%,stroke:.65pt,inset:8pt,breakable:true,{
    block(sticky:true,text(t,weight:"bold",size:14pt))
    c
    if c in (none,[]){v(52pt)}
  })
  sec([一、选题意义],slot("significance"))
  sec([二、研究综述],slot("review"))
  sec([三、研究内容及写作提纲],slots.body)
  sec([四、完成论文所需的条件、拟采用的研究方法、技术路线（或研究思路）],slot("methods"))
  sec([五、研究工作进度安排及各阶段预期达到的目标],slot("schedule"))
  if slots.bibliography not in (none,[]){
    sec([六、主要参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))
  }
  if not blind{
    sec([指导教师意见：],{slot("mentor-opinion");align(right,[指导教师签字：　　　　年　月　日])})
    sec([开题答辩意见：],{slot("defense-opinion");align(right,[签字：　　　　年　月　日])})
  }
}
