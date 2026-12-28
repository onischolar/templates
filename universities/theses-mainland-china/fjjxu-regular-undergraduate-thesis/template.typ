#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let bak=zh-fangsong+latin-serif
  let ts(c,size:12pt,face:bak,bold:false)=text(c,font:face,size:size,weight:if bold{"bold"}else{"regular"})
  let bk(c,size:14pt)=ts(c,size:size,face:zh-sans)
  let ss(c,size:15pt)=ts(c,size:size,face:zh-serif+latin-serif)
  let flat(c)={set par(first-line-indent:0pt,justify:false);c}
  let center-c(c)=align(center,flat(c))
  let br()=pagebreak(weak:true)
  let lead=16pt
  set document(title:title,author:names)
  set text(font:bak,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:24pt,all:true),justify:true)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(top:114.25pt,bottom:48pt,left:0pt,right:0pt))[
      #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      #pad(left:241.6pt,image("official-emblem.png",width:135pt,alt:"福建江夏学院校徽"))
      #v(20.5pt)
      #pad(left:134.6pt,image("official-wordmark.png",width:345.05pt,alt:"福建江夏学院"))
      #v(18.9pt)
      #center-c(ts([本科毕业论文(设计)],size:36pt,face:zh-kai))
      #v(36pt)
      #pad(left:139.9pt,right:80pt)[
        #for (key,val) in (([题　　目],title),([学生姓名],names.join("、")),([学　　号],m("student_id")),([院　　部],m("college")),([年　　级],m("cohort")),([专　　业],m("major")),([指导教师],m("supervisor")),([职　　称],m("supervisor_title")),([完成日期],m("completion_date"))){
          grid(columns:(74pt,1fr),align:(left+top,center+top),ss(key,size:16pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),center-c(ss(val,size:16pt))))
          v(9.5pt)
        }
      ]
    ]
    page(margin:(top:88.7pt,bottom:65pt,left:62.4pt,right:62.4pt))[
      #set par(leading:14.2pt,spacing:14.2pt,first-line-indent:0pt,justify:true)
      #center-c(bk([福建江夏学院],size:22pt))
      #v(8pt)
      #center-c(bk([本科毕业论文（设计）作者诚信声明书],size:22pt))
      #v(30pt)
      #ss([本人郑重声明：])
      #par(first-line-indent:28pt,ss([兹提交的毕业论文（设计）《#title》，是本人在指导老师 #m("supervisor") 的指导下独立研究、撰写的成果；论文（设计）未剽窃、抄袭他人的学术观点、思想和成果，未篡改研究数据，论文（设计）中所引用的文字、研究成果均已在论文（设计）中以明确的方式标明；在毕业论文（设计）工作过程中，本人恪守学术规范，遵守学校有关规定，依法享有和承担由此论文（设计）产生的权利和责任。]))
      #v(60pt)
      #pad(left:189pt)[#ss([学生（签名）：])#linebreak()#h(135pt)#ss([年　　月　　日])]
    ]
    page(margin:(top:113pt,bottom:65pt,left:62.4pt,right:62.4pt))[
      #set par(leading:14.2pt,spacing:14.2pt,first-line-indent:0pt,justify:true)
      #center-c(ss([福建江夏学院],size:22pt))
      #v(7pt)
      #center-c(ss([本科毕业论文（设计）指导教师承诺保证书],size:22pt))
      #v(28pt)
      #ss([本人郑重承诺：])
      #par(first-line-indent:30pt,ss([我已按有关规定对本篇毕业论文(设计)的选题与内容进行了认真指导和审核，且提交的毕业论文(设计)终稿与上传至“大学生论文管理系统”检测的电子文档相吻合，未发现弄虚作假、抄袭的现象，本人愿承担指导教师的相关责任。]))
      #v(60pt)
      #pad(left:189pt)[#ss([指导教师（签名）：])#linebreak()#h(127.6pt)#ss([年　　月　　日])]
    ]
  }
  let start=<fjjxu-paper-start>
  set page(header:context place(top,dy:40pt,block(width:100%,align(right,flat(ts([福建江夏学院本科毕业论文（设计）],size:10.5pt))))),
    footer:context place(bottom,dy:-42pt,block(width:100%,center-c(ts(str(here().page() - query(start).first().location().page()+1),size:10.5pt)))),
    header-ascent:0pt,footer-descent:0pt)
  [#metadata(none)<fjjxu-paper-start>]
  center-c(bk(title,size:22pt))
  v(14pt)
  let abstract(which,label,kw-label,keys)=if has(s(which)){
    set text(size:10.5pt)
    set par(leading:17.5pt,spacing:17.5pt,first-line-indent:(amount:21pt,all:true))
    [#ts(label,size:10.5pt,bold:true)#s(which)]
    if keys.len()>0{parbreak();[#ts(kw-label,size:10.5pt,bold:true)#keys]}
  }
  abstract("abstract",[摘要：],[关键词：],m("keywords"))
  if has(m("title_en")){center-c(ts(m("title_en"),size:14pt,face:latin-serif,bold:true))}
  abstract("abstract-en",[Abstract: ],[Keywords: ],m("keywords_en"))
  let circle(n)=if n<=20{str.from-unicode(0x245f+n)}else{str(n)}
  set footnote(numbering:circle)
  set footnote.entry(indent:1em)
  show footnote.entry:set text(size:10.5pt)
  let numbers(..a)={
    let ar=a.pos()
    if ar.len()==1{numbering("一、",ar.last())}
    else if ar.len()==2{numbering("（一）",ar.last())}
    else if ar.len()==3{numbering("1．",ar.last())}
    else if ar.len()==4{numbering("（1）",ar.last())}
    else{circle(ar.last())}
  }
  set heading(numbering:numbers)
  show heading:hd=>block(width:100%,sticky:true,above:lead,below:lead,flat(if hd.level==1{
    bk([#context if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#hd.body])
  }else{
    ts([#context if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#hd.body])
  }))
  show figure:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  s("body")
  if has(s("bibliography")){
    heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:10.5pt,leading:17.5pt,entry-spacing:17.5pt)
  }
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
  if has(s("appendix")){pagebreak(weak:true);render-appendix(s("appendix"), bare:{heading([附录],numbering:none)})}
}
