#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind")==true
  let g(k)=if blind{""}else{m(k)}
  let title=m("title")
  let student=if g("student_name")!=""{g("student_name")}else{g("author")}
  let br()=pagebreak(weak:true)
  let no(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,no(c))
  let tx(n,c,font:zh-sans,b:false)=text(font:font,size:n,weight:if b{"bold"}else{"regular"},c)
  let z(x)=[#metadata(none)#x]
  let folios=(toc:<qlu-toc>,chs:<qlu-cn>,eng:<qlu-en>,main:<qlu-main>)
  let stamp(k)=if m(k)==""{[　　年　　月　　日]}else{[#m(k)]}
  let sig(k)=if g(k)==""{box(width:56pt,line(length:56pt,stroke:.6pt))}else{box(image("/"+g(k).trim("/",at:start)))}
  set document(title:title,author:if student==""{()}else{(student,)})
  set page(paper:"a4",margin:25mm,header:none,footer:none)
  set text(font:(..latin-serif, ..zh-serif),lang:"zh",size:12pt,top-edge:.91em,bottom-edge:-.09em)
  set par(first-line-indent:(amount:24pt,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    for inner in (false,true){
      page[
        #set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
        #place(top+left,dy:-16.6pt,line(length:100%,stroke:.75pt))
        #if inner{v(136pt)}else{
          v(49pt)
          mid(image("cover-wordmark.png",width:283.85pt, alt: "齐鲁工业大学校名"))
          v(23pt)
        }
        #mid(text(font:zh-sans,size:if inner{24pt}else{36pt},weight:"bold",tracking:if inner{2.8pt}else{3.4pt})[本科毕业论文（设计）])
        #v(if inner{84pt}else{98pt})
        #block(height:if inner{169pt}else{164pt},width:100%,mid(block(width:90%,tx(16pt,[#title],b:true))))
        #for (l,val) in (([学部（学院）],g("school")),([专#h(10pt)业#h(10pt)班#h(10pt)级],g("major_class")),([学#h(10pt)生#h(10pt)姓#h(10pt)名],student),([学#h(55pt)号],g("student_id")),([导#h(10pt)师#h(10pt)姓#h(10pt)名],g("supervisor"))){
          pad(left:73pt,grid(columns:(95pt,164pt),column-gutter:10pt,align:(left,center),
            if l==[学部（学院）]{tx(14pt,l)}else{block(width:95pt,align(left,tx(14pt,l)))},
            block(width:100%,stroke:(bottom:.8pt),inset:(bottom:1.3pt),mid(tx(14pt,[#val],font:zh-serif)))))
          v(19pt)
        }
        #if inner [
          #v(1fr)
          #mid(tx(14pt,[#g("date_year") 年　#g("date_month") 月　#g("date_day") 日],b:false))
        ]
      ]
    }
    page[
      #let dtitle(x)=mid(tx(16pt,x,font:zh-serif,b:true))
      #let institution=[齐鲁工业大学本科毕业论文（设计）]
      #let dates(k)=tx(12pt,stamp(k),font:zh-serif)
      #let statement(c)={set par(leading:20.85pt,spacing:20.85pt);c}
      #v(37pt)
      #dtitle(institution)
      #v(17pt)
      #dtitle([原创性声明])
      #v(24pt)
      #statement[本人郑重声明：所呈交的毕业论文（设计），是本人在指导教师的指导下独立研究、撰写的成果。论文（设计）中引用他人的文献、数据、图件、资料，均已在论文（设计）中加以说明，除此之外，本论文（设计）不含任何其他个人或集体已经发表或撰写的成果作品。对本文研究做出重要贡献的个人和集体，均已在文中作了明确说明并表示了谢意。本声明的法律结果由本人承担。]

      #v(40pt)
      #pad(left:216pt,no([毕业论文（设计）作者签名：#sig("originality_signature")]))
      #v(10pt)
      #pad(left:336pt,no(dates("originality_date")))
      #v(18pt)
      #dtitle(institution)
      #v(17pt)
      #dtitle([使用授权说明])
      #v(24pt)

      #statement[本毕业论文（设计）作者完全了解学校有关保留、使用毕业论文（设计）的规定，即：学校有权保留、送交论文（设计）的复印件，允许论文（设计）被查阅和借阅，学校可以公布论文（设计）的全部或部分内容，可以采用影印、扫描等复制手段保存本论文（设计）。]

      #v(15pt)
      #no(grid(columns:(216pt,1fr),row-gutter:12pt,
        [指导教师签名：#sig("supervisor_signature")],[毕业论文（设计）作者签名：#sig("authorization_signature")],
        pad(left:24pt,dates("supervisor_date")),pad(left:120pt,dates("authorization_date"))))
    ]
  }
  let heading-no(h)={
    if h.numbering==none{[]}else{
      let ns=counter(heading).at(h.location())
      tx(if h.level==1{16pt}else{14pt},
        if h.numbering!="1.1"{numbering(h.numbering,..ns)}else if h.level==1{[第#tx(16pt,[#ns.first()],font:latin-serif,b:true)章]}else if h.level==4{[（#ns.at(3,default:1)）]}else{[#numbering("1.1",..ns)]},
        font:if h.level in (2,3){latin-serif}else{zh-sans},b:true)
    }
  }
  let sect(q)=query(q).at(0,default:none)
  let pg(q)=if sect(q)==none{none}else{sect(q).location().page()}
  let head()=move(dy:-10pt,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),
    mid(tx(9pt,[齐鲁工业大学#if not blind and m("cohort")!="" [ #m("cohort") 届]本科毕业论文（设计）],font:(..latin-serif, ..zh-serif)))))
  let foot()=context{
    let p=here().page()
    let b=pg(folios.main)
    let va=pg(folios.chs)
    let ve=pg(folios.eng)
    let a=if va==none{ve}else{va}
    let t=pg(folios.toc)
    let n=if b!=none and p >= b{str(p - b + 1)}else if a!=none and p >= a{numbering("I",p - a + 1)}else if t!=none and p >= t{str(p - t + 1)}
    if n!=none{move(dy:12.5pt,block(width:100%,mid(tx(9pt,[#n],font:latin-serif))))}
  }
  set page(header:head(),footer:foot(),header-ascent:0pt,footer-descent:0pt)
  if m("toc")!=false and (has("abstract") or has("abstract-en")){
    z(folios.toc)
    mid(tx(16pt,[目#h(4*8pt)录],b:true))
    v(19pt)
    let entry(l,p,n,indent:0pt)=no(block(width:100%,inset:(left:indent),link(p,[
      #l#box(width:1fr,repeat(tx(11pt,[.],font:latin-serif),gap:.2pt))#tx(14pt,[#n],font:latin-serif)
    ])))
    context{
      for (q,l) in ((folios.chs,[摘　　要]),(folios.eng,tx(14pt,[ABSTRACT],font:latin-serif,b:true))){
        let o=sect(q)
        if o!=none{
          let begin=if pg(folios.chs)==none{pg(folios.eng)}else{pg(folios.chs)}
          entry(tx(14pt,l),o.location(),numbering("I",o.location().page() - begin + 1))
        }
      }
      show outline.entry:e=>context{
        let h=e.element
        let n=h.location().page() - pg(folios.main) + 1
        let prefix=if h.numbering==none{[]}else if h.numbering!="1.1"{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}else if h.level==1{[第 #counter(heading).at(h.location()).first() 章 ]}else{[#numbering("1.1",..counter(heading).at(h.location())) ]}
        entry(tx(14pt,prefix+h.body,font:(..latin-serif.slice(0,3), ..zh-sans)),h.location(),n,indent:(h.level - 1)*21pt)
      }
      outline(title:none,depth:3)
    }
    br()
  }
  if has("abstract"){
    z(folios.chs)
    mid(tx(16pt,[摘#h(4*8pt)要],b:true))
    v(18pt)
    {
      set text(font:zh-fangsong)
      s("abstract")
      if m("keywords")!=""{no([#tx(12pt,[关键词：],b:true)#m("keywords").replace(regex("[,，；;] *"),"；")])}
    }
    br()
  }
  if has("abstract-en"){
    z(folios.eng)
    mid(tx(16pt,[ABSTRACT],font:latin-serif,b:true))
    v(18pt)
    {
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
      if m("keywords_en")!=""{no([#tx(12pt,[Key words：],font:latin-serif,b:true)#m("keywords_en").replace(regex("[,，；;] *"),"; ")])}
    }
    br()
  }
  z(folios.main)
  set heading(numbering:"1.1")
  show heading:it=>{
    if it.level==1{br();v(8pt)}
    context{
      let x=heading-no(it)
      let y=tx(if it.level==1{16pt}else if it.level <= 3{14pt}else{12pt},it.body,font:(..latin-serif.slice(0,3), ..zh-sans),b:it.level==1)
      block(width:100%,above:if it.level==1{0pt}else{11.4pt},below:11.4pt,
        if it.level==1{mid([#x#if it.numbering!=none{h(5pt)}#y])}else{no([#if it.level==4{h(24pt)}#x#h(5pt)#y])})
    }
  }
  let app-start=<qlu-appendices>
  let ch-fig(sel,n)={
    let p=here().position()
    let ch=query(heading.where(level:1)).filter(h=>{
      let q=h.location().position()
      h.numbering!=none and (q.page < p.page or (q.page==p.page and q.y <= p.y))
    }).at(-1,default:none)
    let a=if ch==none{0}else{counter(heading).at(ch.location()).first()}
    let all=query(sel)
    let k=if ch==none{0}else{all.filter(e=>{
      let q=e.location().position()
      let b=ch.location().position()
      q.page < b.page or (q.page==b.page and q.y < b.y)
    }).len()}
    let ap=query(app-start).at(0,default:none)
    if ap!=none and p.page >= ap.location().page(){
      let base=if ch==none or ch.location().page() < ap.location().page(){ap.location().position()}else{ch.location().position()}
      let before=all.filter(e=>{let q=e.location().position();q.page < base.page or (q.page==base.page and q.y < base.y)}).len()
      [#numbering("A",if a==0{1}else{a})#(n - before)]
    }else{[#(a)-#(n - k)]}
  }
  let itab=figure.where(kind:table)
  let ifig=figure.where(kind:image)
  let eq=math.equation.where(block:true)
  show figure.where(kind:image):set figure(numbering:n=>ch-fig(ifig,n),supplement:[图])
  show figure.where(kind:table):set figure(numbering:n=>ch-fig(itab,n),supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption:set text(font:(..latin-serif, ..zh-serif),size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(align:center+horizon,stroke:(x,y)=>(top:if y==0{1pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show table:t=>block(breakable:true,stroke:(bottom:1pt),t)
  set math.equation(numbering:n=>[(#ch-fig(eq,n))],number-align:right+horizon)
  s("body")
  let end(l,x)={
    heading(numbering:none,l)
    x
  }
  if has("bibliography"){end([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:10pt,entry-spacing:10pt))}
  if not blind and has("acknowledgements"){end([致#h(4*8pt)谢],s("acknowledgements"))}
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
  if has("appendix"){pagebreak(weak:true);render-appendix(s("appendix"))}
}
