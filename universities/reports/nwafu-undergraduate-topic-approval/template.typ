#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let d(k,private:false)={let v=meta.at(k,default:none);if v==none or (private and not named){""}else{str(v)}}
 let f=(..latin-serif,..zh-serif).dedup()
 let tx(x,s:12pt,font:f,b:false)=text(font:font,size:s,weight:if b {"bold"}else{"regular"},top-edge:s,bottom-edge:0pt,[#x])
 let bar(x)=if x=="" {box(line(length:2em,stroke:.5pt))}else{underline(x)}
 let ck(k,x)={box(width:7.8pt,height:7.8pt,stroke:.5pt,if d(k)==x {align(center+horizon,text(size:8pt,[×]))}else{[]});h(.13em);tx(x,s:10.5pt)}
 let c(n,x,a:center+horizon)=table.cell(colspan:n,align:a,x)
 let r(x,h:28.5pt)=grid(columns:(1fr,0pt),align:center+horizon,tx(x),box(width:0pt,height:h))
 let sig(x)=block(width:100%,breakable:false)[#tx(x)　　　#tx([年　月　日])]
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:70.45pt,right:70.35pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:f,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 block(width:100%,above:0pt,below:0pt,pad(left:19.2pt,tx([附件1：（指导教师用）],s:10.5pt,font:zh-sans)))
 v(19.5pt)
 block(width:100%,above:0pt,below:0pt,align(center,tx([西北农林科技大学 #underline(if d("cohort")=="" {"2027"}else{d("cohort")}) 届本科毕业论文（设计）立题审批表],s:15pt,font:zh-sans,b:true)))
 v(20pt)
 block(width:100%,above:0pt,below:0pt,tx([院（系）：#bar(d("department",private:true))　专业年级：#bar(d("program_year",private:true))　姓名：#bar(names.join("、"))　学号：#bar(d("student_id",private:true))],s:15pt,font:zh-sans,b:true))
 v(16pt)
 let st=.5pt
 block(above:0pt,below:0pt,width:100%,breakable:false,table(columns:(62.1pt,22.3pt,22.7pt,39.55pt,36pt,71.25pt,60.2pt,1fr),stroke:st,inset:(x:4.5pt,top:0pt,bottom:6.5pt),align:center+horizon,
  c(3,r([论文（设计）题目],h:30.25pt)),c(5,tx(meta.title)),
  tx([题目来源]),c(5,block[
   #ck("topic_source","国家级课题") #ck("topic_source","省部级课题")
   #v(2.8pt)
   #ck("topic_source","厅局级课题") #ck("topic_source","校级课题")
   #v(2.8pt)
   #ck("topic_source","横向课题") #ck("topic_source","其他")
  ],a:left+horizon),r([性　质],h:49pt),c(1,block[
   #ck("topic_nature","基础研究") #ck("topic_nature","应用研究")
   #v(4.7pt)
   #ck("topic_nature","应用基础研究") #ck("topic_nature","其他")
  ],a:left+horizon),
  c(2,r([题目完成形式],h:28.5pt)),c(6,[#ck("outcome","毕业论文")　#ck("outcome","毕业设计")],a:left+horizon),
  c(2,r([指导教师])),c(2,tx(d("advisor",private:true))),tx([职称]),tx(d("advisor_rank",private:true)),tx([从事专业]),tx(d("advisor_major",private:true)),
  c(2,r([协助指导教师])),c(2,tx(d("assistant",private:true))),tx([职称]),tx(d("assistant_rank",private:true)),tx([从事专业]),tx(d("assistant_major",private:true)),
 ))
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 block(width:100%,breakable:true,above:0pt,below:0pt,table(columns:(1fr,),stroke:st,inset:0pt,align:left+top,
  table.hline(y:0,stroke:none),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #pad(x:5.4pt,top:5.5pt,block(breakable:true)[
   #block(above:0pt,below:0pt,sticky:true,tx([立题理由（立题背景、目的和意义，不少于300字）]))
   #{
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.body
    }
   #if (slots.bibliography not in (none,[])) {block(sticky:true,[参考文献]);render-bib(slots.at("bib_manual", default: none), leading: 3.6pt, entry-spacing: 3.6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)}}
   #if "appendix" in slots {
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.appendix
    }
   ])
   #v(1fr)
   #pad(left:170.4pt,sig([指导教师签名：]))
   #v(10pt)
   #line(length:100%,stroke:st)
   #pad(x:5.4pt,top:6pt,bottom:5pt,block(width:100%,breakable:true)[
    #block(above:0pt,below:0pt,sticky:true,tx([毕业论文（设计）领导工作小组意见：]))
    #if d("review_comments",private:true)!="" {block(above:0pt,below:0pt,tx(d("review_comments",private:true)))}
    #v(26.5pt)
    #pad(left:73pt,sig([组长签名：]))
   ])
  ]),
 ))
}
