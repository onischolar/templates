#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind {()}else{meta.authors.map(a=>a.name)}
  let g(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let pv(k)=if blind{""}else{g(k)}
  let x(k)={let k=slots.at(k,default:[]);if k==none{[]}else{k}}
  let song=latin-serif+zh-serif
  let hei=zh-sans
  set document(title:meta.title,author:names)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  set page(paper:"a4",margin:(x:26mm,top:30mm,bottom:25mm),header:none,footer:none)
  page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    place(top+left,dx:281pt,dy:43pt,text(font:hei,size:14pt,weight:"bold")[学号：#pv("student_id")])
    place(top+left,dx:28.3pt,dy:86pt,image("wordmark.png",width:351pt))
    place(top+center,dy:230pt,text(font:hei,size:18pt)[#underline([　#g("cohort",d:"2027")　])届本科生毕业论文开题报告])
    place(top+left,dx:26.4pt,dy:321pt,block(width:391pt,above:0pt,below:0pt,{
      set par(leading:4pt,spacing:4pt)
      text(font:hei,size:22pt)[题目：#underline(meta.title)]
    }))
    place(top+left,dx:73.6pt,dy:455pt,block(width:314pt,above:0pt,below:0pt,{
      set text(font:hei,size:14pt)
      let optional(c)=context {
        let w=calc.max(105pt,calc.min(178pt,measure([#c]).width + 10pt))
        block(width:w,above:0pt,below:0pt,stroke:(bottom:.55pt),[#c])
      }
      grid(columns:(97pt,1fr),align:bottom,row-gutter:17.2pt,
        [学　　　院：],[语言文化学院],
        [专　　　业：],[汉语国际教育],
        [年 级 班 级：],[#pv("student_class")],
        [学 生 姓 名：],text(size:if names.len()>1 {12pt}else{14pt},names.join("、")),
        [指 导 教 师：],[#pv("advisor")],
        [合作指导教师：],optional(pv("coadvisor")),
        [开题论证日期：],optional(pv("date")),
      )
    }))
  })
  // The cover is its own sheet; the proposal body is printed double-sided.
  pagebreak(to:"odd",weak:true)
  let chapter=counter("nwafu-chinese-edu-proposal-chapter")
  let reset(n)={
    chapter.update(n)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let object-num(n)=numbering("1-1",calc.max(1,chapter.get().first()),n)
  let title=block(width:100%,above:0pt,below:10pt,sticky:true,align(center,{
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    text(font:hei,size:22pt,weight:"bold",meta.title)
  }))
  title
  let head(c,l)={
    let sz=if l==1{15pt}else if l==2{14pt}else{12pt}
    block(width:100%,sticky:true,above:if l==1{20pt}else if l==2{10pt}else{0pt},
      below:if l==1{10pt}else{0pt},
      pad(left:2*sz,text(font:hei,size:sz,weight:"bold",c)))
  }
  set heading(numbering:"1.1")
  let structured=("basis","research-objective","research-plan","expected-results","difficulties","risk-assessment","schedule","advisor-opinion").any(k=>x(k)!=[])
  show heading: hd=>context {
    let h-num=counter(heading).at(hd.location())
    let display=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..h-num)#h(.6em)]}
    if hd.level==1 and not structured {reset(h-num.at(0,default:1))}
    head(display+hd.body,hd.level)
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {block(above:10pt,below:10pt,f)}
    else{set place(clearance:calc.max(10pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:object-num)
  show figure.where(kind:table):set figure(supplement:[表],numbering:object-num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:10pt,below:10pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[（#object-num(n)）],number-align:right+horizon)
  let clean-stroke=(x,y)=>none
  show table: t=>{
    let a=t.children.find(c=>c.func()==table.header)
    if a==none or t.stroke==clean-stroke{t}
    else{
      set text(font:song,size:10.5pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      table(columns:(1fr,)*t.columns.len(),align:t.align,inset:t.inset,stroke:clean-stroke,
        table.header(repeat:true,table.hline(stroke:1.5pt),..a.children,table.hline(stroke:1pt)),
        ..t.children.filter(c=>c!=a),table.hline(stroke:1.5pt))
    }
  }
  set footnote(numbering:n=>context{
    let all=query(footnote)
    let ref=all.at(n - 1,default:none)
    if ref==none{numbering("①",n)}
    else{numbering("①",all.slice(0,n).filter(f=>f.location().page()==ref.location().page()).len())}
  })
  show footnote.entry:set text(font:song,size:9pt)
  show footnote.entry:set par(leading:3.5pt,spacing:3.5pt,first-line-indent:0pt,justify:false)
  let section(n,t,k,empty:false)={
    if empty or x(k)!=[] {
      let q=x(k)
      reset(n)
      head([#n. #t],1)
      counter(heading).update((n,))
      q
    }
  }
  if structured {
    section(1,[选题依据],"basis")
    section(2,[研究目标],"research-objective")
    section(3,[研究（设计）内容],"body",empty:true)
    section(4,[研究方案],"research-plan")
    section(5,[预期结果],"expected-results")
    section(6,[存在困难],"difficulties")
    section(7,[风险评估],"risk-assessment")
    section(8,[进度安排],"schedule")
    if not blind {
      section(9,[指导教师意见（签名）],"advisor-opinion",empty:true)
      v(10pt)
      align(right)[指导教师签名：　　　　　　　　　年　月　日]
    }
  } else { x("body") }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    block(width:100%,above:20pt,below:10pt,sticky:true,
      align(center,text(font:hei,size:15pt,weight:"bold")[参考文献]))
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:2em)
  }
}
