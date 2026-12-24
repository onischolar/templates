#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let en=true
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let name=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let mood=(浅黄:rgb("#fff8d7"),浅绿:rgb("#eef8e8"),浅蓝:rgb("#eef7fe")).at(g("cover_color"),default:white)
  let face=zh-serif
  let sheet=(paper:"a4",margin:(top:20mm,bottom:20mm,left:25mm,right:20mm))
  let leaf(c,fill:white)=page(..sheet,fill:fill,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let cen(c,size:16pt,font:face,weight:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(c,font:font,size:size,weight:weight)
  })
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let next()=pagebreak(weak:true)
  let start()={
    if en{
      [#metadata(none)<zjnu-end>]
      pagebreak(weak:true,to:"odd")
      [#metadata(none)<zjnu-start>]
    }else{next()}
  }
  let empty-back(p)=en and query(<zjnu-end>).any(x=>x.location().page()==p - 1) and query(<zjnu-start>).any(x=>x.location().page()==p + 1)
  let folio(fmt)=context if not empty-back(here().page()){move(dy:24pt,cen(counter(page).display(fmt),size:9pt,font:latin-serif,weight:"regular"))}
  let header=context if not empty-back(here().page()) {cen(meta.title,size:9pt,font:if en{latin-serif}else{face},weight:"regular")}
  let circles="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  let circ(i)=if i<=circles.len(){circles.at(i - 1)}else{[(#i)]}
  let number(..ns)={
    let a=ns.pos();let i=a.last();let n=a.len()
    if g("traditional_numbering")==true {
      let s=numbering("一",i)
      (([#s、],[(#s)],[#i],[（#i）],circ(i)).at(n - 1,default:[#i]) + h(1em))
    }else if n==1{
      (if en{[Chapter #i:]}else{[第#(i)章]}) + h(1em)
    }else if n==5 {[(#i)#h(1em)]}
    else{[#numbering("1.1",..a)#h(1em)]}
  }
  show: oni-academic-defaults
  set document(title:meta.title,author:name)
  set text(font:if en{latin-serif+face}else{face},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    v(if en{20pt}else{62pt})
    if not blind{align(center,grid(columns:(79pt,231pt),gutter:5pt,align:horizon,
       image("seal.jpg",width:79pt,alt:"Zhejiang Normal University seal"),image("wordmark.png",width:231pt,alt:"Zhejiang Normal University")))}
    else{v(76pt)}
    v(if en{29pt}else{52pt})
    cen([本科毕业论文(设计)],size:36pt,font:zh-sans)
    if en{v(4pt);cen([Graduation Thesis (Design) of#linebreak()Undergraduate],size:26pt,font:latin-serif)}
    v(1fr)
    let rule(v)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.6pt),v)
    let row(k,v,w:if en{5.2em}else{4.2em})=grid(columns:(w,1fr),gutter:5pt,align:left+bottom,k,rule(v))
    let cols(k,v,k2,v2)=grid(columns:(if en{3.5em}else{5.2em},1fr,if en{6em}else{2.5em},1fr),gutter:5pt,align:left+bottom,k,rule(v),k2,rule(v2))
    align(center,block(width:86%,{
      set text(size:16pt)
      if en{
        row([T i t l e:],meta.title)
        v(3pt);text([(English title)],size:15pt)
        v(10pt);row([题　目：],g("title_zh"))
        v(3pt);text([(Chinese title)],size:15pt)
      }else{row([题　目：],meta.title)}
      v(if en{13pt}else{26pt})
      row(if en{[College:]}else{[学　院：]},p("department"))
      v(if en{6pt}else{12pt});row(if en{[Major:]}else{[专　业：]},p("major"))
      v(if en{6pt}else{12pt});row(if en{[Class:]}else{[班　级：]},p("cohort"))
      v(if en{6pt}else{12pt})
      let author-label=if en{[Name:]}else{[作者姓名：]}
      let uid-label=if en{[Student NO:]}else{[学号：]}
      let authors=name.join(if en{", "}else{"、"})
      if name.len()>2{
        row(author-label,authors,w:5.2em)
        if not blind and p("student_id")!=""{
          v(4pt);row(uid-label,p("student_id"),w:if en{6em}else{5.2em})
        }
      }else{cols(author-label,authors,uid-label,p("student_id"))}
      v(if en{6pt}else{12pt})
      if en{
        row([Name of Supervisor:],p("advisor"),w:10em);v(6pt)
        row([Academic Title of Supervisor:],p("advisor_rank"),w:13em)
      }else{cols([指导老师：],p("advisor"),[职称：],p("advisor_rank"))}
    }))
    v(if en{13pt}else{54pt});cen(g("date"),size:16pt);v(if en{18pt}else{45pt})
  },fill:mood)}
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      set text(size:16pt,font:if en{latin-serif}else{face})
      set par(leading:if en{15pt}else{30pt})
      v(if en{40pt}else{21pt})
      cen(if en{[Dissertation Original Statement]}else{[学位论文原创性声明]},size:22pt)
      v(if en{15pt}else{52pt})
      [I declare that the Graduation Design (Thesis) submitted has been independently done by myself under the instruction of my supervisor with the requirements and regulations of our university. In the course of composing my Graduation Design (Thesis), I have observed the academic rules and the relevant regulations. All the citations have been listed about their published and unpublished sources by the name of the author, the title of magazine or book, the title of the articles, for those published sources, also including the information of the published time, edition, the publishing house, and the publishing place and so on. No plagiarism can be found in this design (thesis) by copying or falsifying the data from others in their academic articles or books. I will be responsible for the violation against the faith regulations and requirements and accept the punishment.]
      v(1fr)
      align(right,if en{[Signature:　　　　　　　　　]}else{[承诺人签名（手写）：　　　　　　　]})
      v(14pt);align(right,if en{[Date:　　　　　　　　　]}else{[　　　年　　　月　　　日]})
      v(48pt)
    })}
    if g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
    else{leaf({
      set text(size:16pt,font:if en{latin-serif}else{face})
      set par(leading:if en{15pt}else{30pt})
      v(if en{60pt}else{21pt})
      cen(if en{[Thesis Use Authorization Statement]}else{[学位论文版权使用授权书]},size:if en{20pt}else{22pt})
      v(if en{40pt}else{52pt});[I fully understand the Zhejiang Normal University’s regulations of reserving and using thesis, namely: the university has the right to reserve and submit the thesis including hard and soft copy to the relevant state authorities or institutions. Allow the thesis is consulted and borrowed. The university can use photocopying, scanning and other means to preserve or assemble degree thesis. Agree University to publish and spread all or part of thesis in different media in different ways.]
      parbreak();[Confidential degree thesis after decryption abides by this agreement.]
      v(1fr)
      [#if en{[Author signature]}else{[作者签名：]}　　　　　　　　　#if en{[Supervisor’s signature]}else{[导师签名：]}]
      v(26pt);align(right,if en{[日期/Date：　　 年　 月　 日]}else{[日期：　　 年　 月　 日]});v(if en{100pt}else{45pt})
    })}
  }
  set heading(numbering:number)
  show heading:it=>{
    let l=it.level
    set text(font:if en{latin-serif+face}else{face},size:(16pt,14pt,12pt).at(l - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    if l==1{v(12pt,weak:false)}
    align(if l==1{center}else{left},block(above:if l==1{0pt}else{8pt},below:if l==1{13pt}else{5pt},sticky:true,it))
  }
  let front-title(c,latin:false)={v(12pt,weak:false);cen(c,font:if latin{latin-serif}else{face});v(18pt)}
  let keywords(tag,ks,s)=if ks.len()>0{v(12pt);block([#strong(tag)#ks.join(s)])}
  let list=nodes(slots.body)
  if "abstract" in slots or "abstract-en" in slots{
    start()
    set page(..sheet,header:none,footer:folio("I"),footer-descent:2pt,numbering:none)
    counter(page).update(1)
    let primary-is-english=en and "abstract-en" not in slots and not meta.is_cjk
    if "abstract" in slots and not primary-is-english{
      front-title([摘　　要])
      {set text(font:face);slots.abstract;keywords([关键词：],meta.keywords_list,"；")}
    }
    if "abstract-en" in slots or primary-is-english{
      if "abstract" in slots and not primary-is-english{start()}
      front-title([Abstract],latin:true)
      {set text(font:latin-serif,lang:"en");slots.at("abstract-en",default:slots.at("abstract",default:[]));keywords([Keywords: ],if primary-is-english{meta.keywords_list}else{meta.keywords_en_list},"; ")}
    }
  }
  if list.any(root){
    start()
    set page(..sheet,header:none,footer:folio("i"),footer-descent:2pt,numbering:none)
    counter(page).update(1)
    front-title(if en{[Table of Contents]}else{[目　　录]},latin:en)
    set text(size:if en{9pt}else{10.5pt})
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt)
    outline(title:none,depth:3,indent:1em)
  }
  start()
  set page(..sheet,header:header,header-ascent:0mm,footer:folio("1"),footer-descent:2pt,numbering:none)
  counter(page).update(1);counter(heading).update(0)
  set figure(gap:10.5pt)
  show figure:set text(size:10.5pt)
  show figure:set align(left)
  set figure.caption(separator:h(.55em))
  show figure.caption:it=>block(sticky:it.kind==table,width:100%,align(center,it))
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    let pieces=nodes(f.body)
    let tb=pieces.find(x=>x.func()==table)
    let hd=if tb==none{none}else{tb.children.at(0,default:none)}
    if tb==none or hd==none or hd.func()!=table.header or tb.children.any(k=>k.func()==table.hline){block(breakable:true,above:12pt,below:12pt,f)}else{
      block(width:100%,breakable:true,above:12pt,below:12pt,{
        if f.caption!=none{block(width:100%,sticky:true,below:10.5pt,f.caption)}
        for x in pieces.filter(x=>x.func()!=table){x}
        table(columns:tb.columns,stroke:none,table.header(table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:.5pt)),..tb.children.slice(1),table.hline(stroke:1.5pt))
      })
    }
  }
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show math.equation:set text(size:10.5pt)
  set math.equation(supplement:if en{[Equation]}else{[式]},number-align:right)
  set footnote(numbering:circ)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show super: it=>{
    show regex("\\[([0-9]+):([^\\]]+)\\]"): c=>{
      let captures=c.text.match(regex("\\[([0-9]+):([^\\]]+)\\]")).captures
      [\[#captures.first()\](#captures.last())]
    }
    it
  }
  let sec(t,c)={
    start();heading(t,numbering:none);c
  }
  let series(xs,app:false)={
    let ch=0
    for x in xs{
      if root(x){
        if ch>0{start()}
        ch+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        if app{
          let h=heading(x.body,numbering:none,outlined:false)
          let l=x.at("label",default:none);if l==none{h}else{[#h#l]}
        }else{x}
      }else{
        let i=calc.max(1,ch)
        let fmt=if app{"A-1"}else{"1-1"}
        set figure(numbering:k=>numbering(fmt,i,k))
        set math.equation(numbering:k=>[(#numbering(fmt,i,k))])
        x
      }
    }
  }
  series(list)
  if slots.bibliography!=none and slots.bibliography!=[]{
    start()
    {
      show heading:it=>{v(12pt,weak:false);cen(if en{[\[#it.body\]]}else{[［#it.body］]});v(13pt)}
      heading(if en{[References]}else{[参考文献]},numbering:none,outlined:true)
    }
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt)
  }
  if not blind and "acknowledgements" in slots{sec(if en{[Acknowledgments]}else{[致　　谢]},slots.acknowledgements)}
  if "appendix" in slots{sec(if en{[Appendices]}else{[附　　录]},series(nodes(slots.appendix),app:true))}
}
