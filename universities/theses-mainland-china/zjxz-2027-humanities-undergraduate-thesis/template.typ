
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 set footnote(numbering: page-footnotes("①"))
 let named=not meta.is_blind
 let author=if named {meta.authors}else{()}
 let names=author.map(a=>a.name).join("、")
 let names-en=author.map(a=>a.at("name_en",default:"")).filter(x=>x!=none and x!="").join(", ")
 let d(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let s(k)=slots.at(k,default:[])
 let f=(..latin-serif,..zh-serif).dedup()
 let t(x,sz:12pt,fonts:f,w:"regular")=text(font:fonts,size:sz,weight:w,top-edge:sz,bottom-edge:0pt,[#x])
 let htext(x,sz)=t(x,sz:sz,fonts:zh-sans,w:"bold")
 let frame(x)=block(width:100%,above:0pt,below:0pt,breakable:true,x)
 let mid(x)=frame(align(center,x))
 let pad-field(k,v)=([#htext(k,15pt)],t(v,sz:15pt))
 set document(title:meta.title,author:author.map(a=>a.name))
 set page(paper:"a4",margin:(top:72pt,bottom:42pt,x:90pt),header:none,footer:none,numbering:none)
 set text(font:f,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
 {
  set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  mid(image("wordmark.png",width:404.6pt))
  v(72pt)
  mid(htext([本科毕业设计(论文)],36pt))
  v(46pt)
  mid(htext([（#if d("cohort")!="" {d("cohort")}else{[2027]} 届）],28pt))
  v(48pt)
  block(width:100%,inset:(x:33pt),above:0pt,below:0pt)[
   #grid(columns:(65pt,1fr),..pad-field([题　目：],meta.title))
   #if d("subtitle")!="" {align(center,t([——#d("subtitle")],sz:15pt))}
   #v(42pt)
   #grid(columns:(1fr,),row-gutter:18pt,
    [#htext([学　院：],15pt)#t(d("college",private:true),sz:15pt)],
    [#htext([专　业：],15pt)#t(d("major",private:true),sz:15pt)],
    [#htext([班　级：],15pt)#t(d("cohort_class",private:true),sz:15pt)],
    grid(columns:(1fr,1fr),gutter:12pt,[#htext([作者姓名：],15pt)#t(names,sz:15pt)],[#htext([学号：],15pt)#t(d("student_id",private:true),sz:15pt)]),
    grid(columns:(1fr,1fr),gutter:12pt,[#htext([指导老师：],15pt)#t(d("advisor",private:true),sz:15pt)],[#htext([职称：],15pt)#t(d("advisor_title",private:true),sz:15pt)]),
    ..if d("partner",private:true)!="" {(grid(columns:(1fr,1fr),gutter:12pt,[#htext([合作导师：],15pt)#t(d("partner",private:true),sz:15pt)],[#htext([职称：],15pt)#t(d("partner_title",private:true),sz:15pt)]),)}else{()},
    ..if d("grade",private:true)!="" {([#htext([成　绩：],15pt)#t(d("grade",private:true),sz:15pt)],)}else{()},
   )
  ]
  v(if d("partner",private:true)!="" or d("grade",private:true)!="" {14pt}else{35pt})
  mid(t(if d("date_text",private:true)=="" {[二〇　　年　　月]}else{d("date_text",private:true)},sz:15pt))
 }
 if named {
  pagebreak(weak:true)
  set page(margin:(top:128pt,bottom:65pt,left:73.7pt,right:70.9pt))
  let legal(hdr,body,signature,after:145pt)={
   mid(t(hdr,sz:22pt,w:"bold"))
   v(55pt)
   set text(size:16pt,top-edge:16pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:32pt,all:true),leading:30.8pt,spacing:30.8pt)
   body
   v(after)
   set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
   block(width:100%,breakable:false,signature)
  }
  legal([学位论文原创性声明],
    [本人声明所呈交的学位论文（设计）是本人在指导教师的指导下，按照学院有关规定，独立研究完成的。本人在毕业论文（设计）写作过程中恪守学术道德和学术规范，论文中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明并详细列出有关文献的名称、作者、年份、刊物名称和出版文献的出版机构、出版地和版次等内容，除此均为本人观点。论文（设计）中不存在抄袭、剽窃他人学术成果和伪造篡改他人实验数据的情况。如有违规行为，我愿承担一切责任并接受学院处理。],
    align(center,[承诺人签名（手写）：　　　　　　　　　\ 年　　月　　日]))
  pagebreak(weak:true)
  legal([学位论文版权使用授权书],
    [本人完全了解浙江师范大学行知学院有关保留、使用学位论文的规定，即：学院有权保留并向国家有关机关或机构送交论文的复印件和电子文档，允许论文被查阅和借阅，可以采用影印、缩印或扫描等手段保存、汇编学位论文。同意浙江师范大学行知学院可以用不同方式在不同媒体上发表、传播论文的全部或部分内容。

    保密的学位论文在解密后遵守此协议。],
    [作者签名：　　　　　　　　　导师签名：\ #align(right,[日期：　年　　月　　日])],after:200pt)
 }
 pagebreak(weak:true)
 let head=align(center,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),t(meta.title,sz:9pt)))
 set page(margin:(top:28mm,bottom:28mm,left:35mm,right:30mm),header:head,header-ascent:18pt,footer:none,numbering:none)
 let compact=d("levels")=="compact"
 let num(..ns)={
  let n=ns.pos()
  numbering(if compact {if n.len()==1 {"一、"}else if n.len()==2 {"1."}else if n.len()==3 {"（1）"}else{"1）"}} else{
   if n.len()==1 {"一、"}else if n.len()==2 {"（一）"}else if n.len()==3 {"1."}else if n.len()==4 {"（1）"}else{"1）"}
  },n.last())
 }
 set heading(numbering:num)
 show heading:set block(sticky:true,above:8pt,below:5pt)
 show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
 show heading.where(level:1):set align(center)
 show heading.where(level:1):set text(font:f,size:14pt,weight:"bold")
 show heading.where(level:1):it=>{
  if it.numbering!=none {counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  it
 }
 show heading.where(level:2):set pad(left:24pt)
 show heading.where(level:3):set pad(left:24pt)
 show heading.where(level:4):set pad(left:24pt)
 show heading.where(level:5):set pad(left:24pt)
 {
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  v(95pt)
  mid(t([目　　录],sz:18pt,w:"bold"))
  v(32pt)
  outline(title:none,depth:3,indent:15pt)
 }
 pagebreak(weak:true)
 counter(page).update(1)
 set page(footer:context align(center,t(counter(page).display("1"),sz:9pt)),footer-descent:17pt)
 let index-line(title,render)={
  show heading: _=>render
  heading(level:1,numbering:none,outlined:true,title)
 }
 let absline(title,label,body,eng:false)=index-line(title,
  block(width:100%,above:9pt,below:4pt,breakable:true,{
   set text(font:if eng {latin-serif}else{f},size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:21pt,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
   [#strong(label)#body]
  }))
 mid(t(meta.title,sz:22pt,w:"bold"))
 if d("subtitle")!="" {mid(t([——#d("subtitle")],sz:16pt))}
 if named {
  if d("college",private:true)!="" or d("major",private:true)!="" or names!="" {
   mid(t([#d("college",private:true)　#d("major",private:true)　#names#if d("student_id",private:true)!="" {[（#d("student_id",private:true)）]}],sz:14pt))
  }
  if d("advisor",private:true)!="" {mid(t([指导老师：#d("advisor",private:true)#if d("advisor_title",private:true)!="" {[（#d("advisor_title",private:true)）]}],sz:14pt))}
  if d("partner",private:true)!="" {mid(t([合作导师：#d("partner",private:true)#if d("partner_title",private:true)!="" {[（#d("partner_title",private:true)）]}],sz:14pt))}
 }
 if s("abstract")!=[] {absline([摘要],[摘要：],s("abstract"))}
 if meta.keywords_list.len()>0 {absline([关键词],[关键词：],meta.keywords_list.join("；"))}
 if d("title_en")!="" or s("abstract-en")!=[] or meta.keywords_en_list.len()>0 {
  if d("title_en")!="" {v(10pt);mid(t(d("title_en"),sz:22pt,fonts:latin-serif,w:"bold"))}
  if d("subtitle_en")!="" {mid(t([— #d("subtitle_en")],sz:16pt,fonts:latin-serif))}
  if named and (names-en!="" or d("advisor_en",private:true)!="" or d("partner_en",private:true)!="") {
   mid(t([#names-en#if d("advisor_en",private:true)!="" {[　Director: #d("advisor_en",private:true)]}#if d("partner_en",private:true)!="" {[　Co-supervisor: #d("partner_en",private:true)]}],sz:14pt,fonts:latin-serif))
  }
  if s("abstract-en")!=[] {absline([英文摘要],[Abstract: ],s("abstract-en"),eng:true)}
  if meta.keywords_en_list.len()>0 {absline([英文关键词],[Key Words: ],meta.keywords_en_list.join("; "),eng:true)}
 }
 show footnote.entry:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
 show raw.where(block:true):oni-raw-block
 let chnum(n)={
  let chapter=query(heading.where(level:1)).filter(a=>a.location().position().page < here().page() or
   (a.location().page()==here().page() and a.location().position().y <= here().position().y)).filter(a=>a.numbering!=none)
  let k=if chapter.len()==0 {1}else{counter(heading).at(chapter.last().location()).first()}
  str(k)+"-"+str(n)
 }
 show figure.where(kind:table):set figure(supplement:[表],numbering:chnum)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
 show figure.caption:set text(font:f,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:9.5pt,spacing:9.5pt)
 set math.equation(numbering:n=>[(#chnum(n))],number-align:right+horizon)
 show table:set text(font:f,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,justify:false,leading:9.5pt,spacing:9.5pt)
 let clear-stroke=(x,y)=>none
 set table(stroke:(x,y)=>(top:if y==0 {1pt}else{none},bottom:if y==0 {.5pt}else{none}),inset:(x:5pt,y:4pt),align:center)
 show table:it=>if it.stroke==clear-stroke {it}else{context {
  let first=here().page()
  let start=here().position().y
  let cols=it.columns
  let n=cols.len()
  let hh=it.children.find(x=>x.func()==table.header)
  if hh==none {block(breakable:true,stroke:(bottom:1pt),it)}else{
   let later=context {
    if here().page()>first {
     let ff=query(figure.where(kind:table)).filter(x=>x.location().page() < first or (x.location().page()==first and x.location().position().y <= start))
     if ff.len()>0 {
      let f=ff.last()
      block(width:100%,inset:(bottom:5pt),align(right,[续表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))
     }
    }
   }
   let hh2=table.header(table.cell(colspan:n,inset:(x:1pt,y:0pt),stroke:none,later),table.hline(stroke:1pt),..hh.children,table.hline(stroke:.5pt),repeat:true)
   table(columns:cols,inset:it.inset,align:it.align,stroke:clear-stroke,..it.children.map(x=>if x==hh{hh2}else{x}),table.hline(stroke:1pt))
  }
 }}
 s("body")
 if slots.bibliography not in (none,[],[ ]) {
  heading(level:1,numbering:none,[参考文献])
  set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  {
    slots.at("bib_manual", default: none)
    if slots.bib_entries.len()>0 {
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:9.5pt,entry-spacing:9.5pt)
    }
  }
 }
 if named and s("acknowledgements")!=[] {heading(level:1,numbering:none,[致谢]);s("acknowledgements")}
 let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
 if s("appendix")not in (none,[],[ ]) {pagebreak(weak:true);render-appendix(s("appendix"), bare:{heading(level:1,numbering:none,[附录])})}
}
