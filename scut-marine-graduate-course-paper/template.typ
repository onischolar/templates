#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let yes(x)=x not in (none,"",[],[ ])
 let blind=m("is_blind")==true
 let a=m("authors",d:())
 let authors=if blind{()}else{a.map(x=>x.at("name",default:"")).filter(yes)}
 let english=if blind{()}else{a.map(x=>x.at("name_en",default:"")).filter(yes)}
 let val(k)=if blind{""}else{str(m(k))}
 let phd=m("degree")=="博士"
 let en=m("body_language")=="英文"
 let f=if en{latin-serif+zh-serif}else{zh-serif}
 let t=m("title")
 let te=m("title_en")
 let sel(k,v)={box(width:8pt,height:8pt,stroke:.65pt)[#if m(k)==v and not blind{align(center+horizon,text([✓],size:6.5pt))}];h(3pt)}
 let plain(x)={set par(first-line-indent:0pt,justify:false);x}
 let ctr(x)=align(center,plain(x))
 let tx(x,z:12pt,b:false,f:f)=text([#x],font:f,weight:if b{"bold"}else{"regular"},size:z,top-edge:z,bottom-edge:0pt)
 let sa(x,z:12pt,b:true)=tx(x,z:z,b:b,f:zh-sans)
 let block-mid(x,below:0pt)=block(width:100%,below:below,sticky:true,ctr(x))
 set document(title:t,author:authors)
 set text(font:f,size:12pt,lang:if en{"en"}else{"zh"},top-edge:12pt,bottom-edge:0pt)
 set par(leading:19.2pt,spacing:19.2pt,justify:true,first-line-indent:(amount:24pt,all:true))
 set page(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm),header:none,footer:none)
 show raw.where(block:true):oni-raw-block
 {
 set page(margin:(left:77.45pt,right:63.25pt,top:70.85pt,bottom:64pt))
 page[
   #ctr(image("wordmark.png",width:280.85pt))
   #v(.9pt)
   #ctr(sa([研#h(13.7pt)究#h(13.7pt)生#h(13.7pt)课#h(13.7pt)程#h(13.7pt)论#h(13.7pt)文],z:22pt))
   #v(47.2pt)
   #ctr(sa(t,z:18pt))
   #if authors.len()>0{v(11.4pt);ctr(sa([研究生：#authors.join("、")],z:16pt))}
   #v(1fr)
   #pad(left:7.7pt)[#grid(columns:(1.15fr,1fr),column-gutter:12pt,plain(sa([提交日期： #if yes(val("date")){val("date")}else{[　年　月　日]}])),plain(sa([研究生签名：])))]
   #v(-14.45pt)
   #let cell(x)=plain(sa(x))
   #table(columns:(69.5pt,140.5pt,63.8pt,1fr),stroke:.5pt,align:(left+horizon),inset:(x:5.5pt,y:5.6pt),
      cell([学　　号]),cell(val("student_id")),cell([学　　院]),cell([海洋科学与工程学院]),
      cell([课程编号]),cell(val("course_code")),cell([课程名称]),cell(val("course_name")),
      cell([学位类别]),cell([#sel("degree","博士")博士　#sel("degree","硕士")硕士]),cell([任课教师]),cell(val("instructor")),
      cell([学习形式]),cell([#sel("study_mode","全日制")全日制　#sel("study_mode","非全日制")非全日制]),cell([学　　期]),cell(val("term")))
   #v(304.65pt)
 ]
 set page(margin:(left:77.45pt,right:63.25pt,top:81.55pt,bottom:64pt))
 page[
   #block(width:100%,height:300.45pt,stroke:.5pt,inset:(left:5.5pt,top:14.8pt))[#plain(sa([教师评语：]))]
   #v(-18.65pt)
   #block(width:100%,height:106.5pt,stroke:.5pt,inset:(x:5.5pt,top:14.8pt))[
      #grid(columns:(1fr,1.25fr,1fr),column-gutter:5pt,plain(sa([成绩评定：　　分])),plain(sa([任课教师签名：])),plain(sa([　年　月　日])))
   ]
 ]
 }
 if yes(s("abstract")) or yes(s("abstract-en")) or yes(s("body")) or yes(s("bibliography")){
  set page(footer:context {
    let first=query(<scut-course-first>).first().location().page()
    align(center,move(dx:-7.1pt,dy:15.5pt,tx(here().page()-first+1,z:10.5pt,f:latin-serif)))
  },footer-descent:0pt)
  [#metadata(none)<scut-course-first>]
  let z=18pt
  v(74.6pt)
  let h=if en{14pt}else{12pt}
  let lab(a)=tx(a,b:true)
  block-mid(tx(t,z:z,b:true),below:46.2pt)
  if authors.len()>0{block-mid(tx(if en and english.len()>0{english.join(", ")}else{authors.join("、")},z:14pt,b:true),below:36.6pt)}
  let abs(k,title)=if yes(s(k)){
     block(width:100%,above:0pt,below:32.1pt,plain([#lab(title)#s(k)]))
  }
  let keys(k,n)=if yes(m(k)){
     block(width:100%,below:37pt,plain([#lab(n)#m(k).replace(regex("[，,；;] *"),if k=="keywords" and not en{"；"}else{", "})]))
  }
  if en {
      if yes(s("abstract-en")){abs("abstract-en",[Abstract: ]);keys("keywords_en",[Key words: ])}
      else if yes(s("abstract")){abs("abstract",[Abstract: ]);keys("keywords",[Key words: ])}
  } else {
      if yes(s("abstract")){abs("abstract",[摘要：]);keys("keywords",[关键词：])}
      else if yes(s("abstract-en")) and not phd{abs("abstract-en",[Abstract: ]);keys("keywords_en",[Key words: ])}
  }
  set heading(numbering:"1.1")
  show heading:set text(size:h,weight:"bold",font:f)
  show heading:set block(above:19.2pt,below:19.2pt,sticky:true)
  s("body")
  if yes(s("bibliography")){
    block(width:100%,above:19.2pt,below:16.8pt,sticky:true,plain(lab(if en{[References]}else{[参考文献]})))
    render-bib(s("bibliography"),size:10.5pt,leading:16.8pt,entry-spacing:16.8pt)
  }
  if not en and (yes(s("abstract-en")) or (phd and yes(te))){
     if yes(te){block(width:100%,sticky:true,above:42pt,below:42.2pt,ctr(tx(te,z:18pt,b:true,f:latin-serif)))}
     if english.len()>0{block-mid(tx(english.join(", "),z:14pt,b:true,f:latin-serif),below:34.6pt)}
     set text(font:latin-serif,lang:"en")
     abs("abstract-en",[Abstract: ])
     keys("keywords_en",[Key words: ])
  }
 }
}
