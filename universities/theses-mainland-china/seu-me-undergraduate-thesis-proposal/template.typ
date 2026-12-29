#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let private(k)=if blind {""}else{get(k)}
  let names=if blind {()} else {meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(left:81pt,right:82.3pt,top:72pt,bottom:72pt),header:none,footer:none)
  set document(title:meta.title,author:names)
  set page(..paper)
  let cap(c,size:18pt,weight:"regular")=text(font:zh-sans,weight:weight,size:size,c)
  let exact(x,y,w,c)=place(top+left,dx:x - 81pt,dy:y - 72pt,block(width:w,c))
  let fit(w,limit,c)=context {
    let sizes=(16pt,15pt,14pt,13pt,12pt,11pt,10pt,9pt,8pt)
    let result=sizes.find(sz=>measure(text(size:sz,c),width:w).height<=limit)
    align(center,text(size:if result==none{8pt}else{result},c))
  }
  page(..paper,{
    set text(font:zh-sans,size:18pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    exact(198.2pt,72pt,198.9pt,image("wordmark.png",alt:"东南大学校徽及校名",width:198.9pt))
    exact(81pt,153pt,432pt,align(center,text(tracking:.65pt,cap([本科毕业设计（论文）开题报告],size:26pt,weight:"bold"))))
    exact(103.1pt,274pt,111pt,[毕业设计])
    exact(85.2pt,321.2pt,125pt,[（论文）题目])
    for y in (306.3pt,353.6pt){exact(226.4pt,y,273pt,line(length:100%,stroke:.5pt))}
    context {
      let units=meta.title.clusters()
      let native=measure(text(size:16pt,meta.title)).width
      if native<=273pt {exact(226.4pt,273pt,273pt,fit(273pt,31pt,meta.title))}
      else {
        let mid=calc.ceil(units.len()/2)
        exact(226.4pt,272pt,273pt,fit(273pt,30.5pt,units.slice(0,mid).join()))
        exact(226.4pt,319.3pt,273pt,fit(273pt,30.5pt,units.slice(mid).join()))
      }
    }
    let rows=(
      ([学　号：],private("student_id")),([姓　名：],names.join("、")),
      ([学　院：],"机械工程学院"),([专　业：],get("major")),
      ([指导教师：],private("advisor")),([开题日期：],private("proposal_date"))
    )
    for (j,(k,v)) in rows.enumerate(){
      let y=462pt+j*47.3pt
      exact(140.9pt,y,104pt,k)
      exact(241.8pt,y + 32.5pt,218.1pt,line(length:100%,stroke:.5pt))
      exact(241.8pt,y,218.1pt,fit(218.1pt,31.5pt,v))
    }
  })
  set text(font:latin-serif+zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: it=>context {
    let n=if it.numbering==none {[]} else {[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    block(sticky:true,above:6pt,below:5pt,cap(n+it.body,size:10.5pt,weight:"bold"))
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {set block(above:9pt, below:9pt);f}
    else {set place(clearance:calc.max(9pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:9pt,below:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  let head(c)=block(sticky:true,above:0pt,below:8pt,cap(c,size:10.5pt))
  let frame(w,min,label,contents)=block(width:w,stroke:.5pt,inset:(x:5.5pt,y:9.5pt),above:0pt,below:0pt,breakable:true,{
    let piece={head(label);contents}
    context {
      let height=measure(piece,width:w - 11pt).height
      piece
      v(calc.max(0pt,min - height - 19pt))
    }
  })
  v(93.9pt)
  frame(432pt,308.3pt,[一、选题背景和意义：],slot("body"))
  frame(432pt,280.4pt,[二、课题关键问题及难点：],slot("challenges"))
  place(dx:9.1pt,dy:4pt,cap([注：开题报告可单独装订，但在院（系）范围内，封面和装订格式必须统一。],size:10.5pt))
  pagebreak(weak:true)
  frame(432pt,677.5pt,[三、文献综述（或调研报告）：],{
    slot("literature-review")
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      head([参考文献])
      render-bib(slots.bibliography,size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
    }
  })
  pagebreak(weak:true)
  frame(423pt,669.7pt,[四、方案（设计方案、或研究方案、研制方案）论证：],slot("design-proposal"))
  pagebreak(weak:true)
  frame(423pt,680.4pt,[五、进度安排：],slot("schedule"))
}
