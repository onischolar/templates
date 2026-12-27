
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
 show: oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let d(k,private:false)={let a=meta.at(k,default:none);if a==none or (private and not named) {""}else{str(a)}}
 let font=(..latin-serif,..zh-serif).dedup()
 let span(n,x,align:center+horizon)=table.cell(colspan:n,align:align,x)
 let frame(x)=block(width:100%,above:0pt,below:0pt,breakable:true,x)
 let label(x,h)=grid(columns:(1fr,0pt),align:center+horizon,x,box(width:0pt,height:h))
 let vertical(x,h)=block(width:100%,height:h,breakable:true,align(center,v(1pt)+stack(dir:ttb,spacing:9pt,..x.clusters().map(c=>[#c]))))
 let lines(x,h)=grid(columns:(1fr,0pt),align:left+top,pad(x:4pt,y:6pt,[#x]),block(width:0pt,height:h,breakable:true))
 let box-mark(k,x)=[#x#h(.8pt)#box(width:9pt,height:8.5pt,stroke:.5pt,if d(k,private:true)==x {align(center+horizon,text(size:8pt,[×]))}else{[]})]
 let pair(k,a,b)=[#box-mark(k,a)　　　#box-mark(k,b)]
 let st=.5pt
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:36pt,header:none,footer:none,numbering:none)
 set text(font:font,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 v(9.5pt)
 frame(align(center,text(font:zh-sans,size:15pt,[浙江大学材料科学与工程学院本科毕业论文中期检查表])))
 v(5pt)
 frame(table(columns:(34.7pt,7.1pt,42.5pt,78pt,42.5pt,70.9pt,35.4pt,78pt,1fr),stroke:st,inset:(x:4pt,top:0pt,bottom:6pt),align:center+horizon,
  span(2,label([学号],31.7pt)),span(2,d("student_id",private:true)),[姓名],span(2,names.join("、")),[班级],d("student_class",private:true),
  span(3,label([指导教师姓名],31.7pt)),span(4,d("advisor",private:true)),[职称],d("advisor_rank",private:true),
  span(3,label([论文题目],31.7pt)),span(6,meta.title),
 ))
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 frame(table(columns:(34.7pt,1fr),stroke:st,inset:0pt,align:left+top,
  table.hline(y:0,stroke:none),
  table.cell(breakable:true,block(width:100%,height:527pt,breakable:true,place(top+center,dy:184pt,vertical("目前已完成任务",148pt)))),
  table.cell(breakable:true,pad(x:4pt,y:8pt,block(width:100%,breakable:true)[
   主要内容：（学生填写，毕业论文进展情况，字数不少于1000字）
   #parbreak()#{
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.body
    }
   #if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {block(sticky:true,[参考文献]);slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)}
   #if "appendix" in slots {
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.appendix
    }
  ])),
  [],frame(table(columns:(48%,1fr),stroke:none,inset:(x:4pt,top:0pt,bottom:6pt),align:left+horizon,
   table.vline(x:1,stroke:st),label([是否符合任务书要求的进度（导师填写）],35pt),align(center+horizon,pair("on_schedule","是","否")))),
 ))
 pagebreak(weak:true)
 frame(table(columns:(34.7pt,24pt,200pt,49pt,1fr),stroke:st,inset:(x:0pt,top:0pt,bottom:6pt),align:left+top,
  table.cell(rowspan:2,align:center+top,vertical("尚需完成的任务",142pt)),
  span(4,lines([（学生填写）#if d("remaining")!="" {parbreak();d("remaining")}],145pt),align:left+top),
  span(2,label([能否按期完成毕业论文（导师填写）],35pt)),
  span(2,pair("on_time","能","否")),
  table.cell(rowspan:2,align:center+top,vertical("存在的问题和解决办法",204pt)),
  table.cell(align:center+top,vertical("存在问题",93pt)),span(3,lines(d("issues"),102pt),align:left+top),
  table.cell(align:center+top,vertical("拟采取的办法",120pt)),span(3,lines(d("solutions"),125pt),align:left+top),
  span(2,label([指导教师#linebreak()签字],51pt)),[],[日期],d("advisor_date",private:true),
 ))
 v(7pt)
 frame(text(font:zh-sans,size:14pt,weight:"bold",[学院中期抽查（抽查比例：≥25%）]))
 v(5pt)
 frame(table(columns:(59.25pt,1fr),stroke:st,inset:(x:0pt,top:0pt,bottom:6pt),align:left+top,
  table.cell(align:center+top,vertical("抽查小组意见",125pt)),
  pad(x:5pt,y:8pt,block(width:100%,breakable:true)[
   学生对已完成部分的掌握情况，是否能按时完成论文？（由抽查组督导填写）
   #parbreak()#d("review_comment",private:true)
   #parbreak()抽查最终评分：按“优、良、合格、不合格”打分。#d("review_grade",private:true)
   #v(55pt)#align(center,[检查老师签字：])
  ]),
 ))
 v(8pt)
 frame(text(size:10.5pt,[请正反面打印]))
}
