#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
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
 let t(x,s:12pt)=text(font:f,size:s,top-edge:s,bottom-edge:0pt,[#x])
 let r(x,h:32pt)=grid(columns:(1fr,0pt),align:center+horizon,t(x),box(width:0pt,height:h))
 let c(n,x,a:center+horizon)=table.cell(colspan:n,align:a,x)
 let st=.5pt
 let label-side(xs,step:0.1pt,s:10.5pt)=align(center,stack(dir:ttb,spacing:step,..xs.map(x=>t(x,s:s))))
 let sign(lbl,dx)=block(width:100%,breakable:false,above:0pt,below:0pt)[
  #pad(left:dx,t(lbl))
  #v(23pt)
  #align(right,pad(right:8pt,t([年　　月　　日])))
 ]
 let approval(labels,k,sign-label,dx)=block(width:100%,above:0pt,below:0pt,breakable:true,table(columns:(41.7pt,1fr),stroke:st,inset:(x:0pt,top:0pt,bottom:6pt),align:left+top,
  table.cell(align:center+top,breakable:true,pad(top:5.4pt,label-side(labels,step:1.3pt))),
  table.cell(breakable:true,pad(x:5.4pt,top:5.4pt,bottom:7pt,block(width:100%,breakable:true)[
   #block(above:0pt,below:0pt,sticky:true,t([审核意见：]))
   #if d(k,private:true)!="" {block(above:0pt,below:0pt,t(d(k,private:true)))}
   #v(if d(k,private:true)=="" {47pt}else{31.4pt})
   #sign(sign-label,dx)
  ])),
 ))
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:84.65pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:f,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 v(15.3pt)
 block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-sans,size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt,[
  湖州学院#if d("cohort")=="" {box(line(length:36pt,stroke:0.5pt))}else{underline(d("cohort"))}届优秀毕业论文（设计）推荐表
 ])))
 v(38.1pt)
 block(width:100%,above:0pt,below:0pt,breakable:false,table(columns:(92.25pt,128.15pt,78.95pt,1fr),stroke:st,inset:(x:5.4pt,top:0pt,bottom:6pt),align:center+horizon,
  r([作　者]),t(names.join("、")),t([学　号]),t(d("student_id",private:true)),
  r([专　业]),t(d("major",private:true)),t([指导教师]),t(d("advisor",private:true)),
 ))
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 let types=("指导性命题","学生自由命题","学生独立命题","其他")
 let display-types=types.enumerate().map(((i,v))=>{
  let s=("①","②","③","④").at(i)+v
  if d("topic_type")==v {underline(stroke:.55pt,t(s,s:11pt))}else{t(s,s:11pt)}
 })
 block(width:100%,above:0pt,below:0pt,breakable:true,table(columns:(24.85pt,1fr),stroke:st,inset:0pt,align:left+top,
  table.hline(y:0,stroke:none),
  table.cell(align:center+top,breakable:true,place(top+center,dy:8pt,label-side(("毕","业","论","文","撰","写","情","况"),s:12pt,step:24pt))),
  table.cell(breakable:true,block(width:100%,breakable:true)[
   #block(width:100%,above:0pt,below:0pt,breakable:false,table(columns:(67.4pt,128.15pt,78.95pt,1fr),stroke:st,inset:(x:4.4pt,top:0pt,bottom:6pt),align:center+horizon,
    table.hline(y:0,stroke:none),table.vline(x:0,stroke:none),table.vline(x:4,stroke:none),
    r([论文题目]),c(3,t(meta.title),a:left+horizon),
    r([课题类型]),c(3,display-types.join(h(4.5pt)),a:left+horizon),
    r([论文字数]),t(d("word_count")),t([评定成绩]),t(d("result",private:true)),
   ))
   #pad(x:5.4pt,top:5.4pt,block(width:100%,breakable:true)[
    #block(above:0pt,below:0pt,sticky:true,t([论文要点（作者填写）]))
    #{
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.body
    }
    #if slots.at("bibliography",default:none) not in (none,[]) {block(sticky:true,[参考文献]);{ {set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)}}}
    #if "appendix" in slots {
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.appendix
    }
   ])
   #v(172pt)
  ]),
 ))
 approval(("系毕","业设","计","（论","文）","领导","小组","审核","意见"),"group_opinion",[组长（签名）],204pt)
 approval(("二级","学院","学位","评定","委员","审核","意见"),"faculty_opinion",[学院学位评定委员会主任（签名）],94pt)
}
