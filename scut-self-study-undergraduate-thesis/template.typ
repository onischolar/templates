#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let cn=zh-serif+latin-serif
  let tx(x,z:12pt,f:cn,b:false)=text(x,size:z,font:f,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let sig()=box(width:70pt,line(length:100%,stroke:.45pt))
  let sec(x,z:22pt,f:zh-sans)=block(width:100%,sticky:true,above:15.6pt,below:15.6pt,mid(tx(x,z:z,f:f,b:true)))
  set document(title:title,author:authors)
  set page(paper:"a4",margin:25mm,header:none,footer:none)
  set text(font:cn,size:12pt,lang:"zh",overhang:false,top-edge:12pt,bottom-edge:0pt)
  set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:24pt,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      #align(center,image("wordmark.jpg",width:352pt))
      #v(70pt)
      #mid(tx([高等教育自学考试],z:22pt,f:zh-sans,b:true))
      #v(58pt)
      #mid(tx([毕业论文（设计）],z:36pt,f:zh-sans,b:true))
      #v(84pt)
      #mid(underline(offset:3pt,stroke:.75pt,tx(title,z:22pt,f:zh-sans,b:true)))
      #v(1fr)
      #let row(k,v)=grid(columns:(93pt,1fr),column-gutter:5pt,align:(left+top,center+top),
        tx(k,z:15pt,b:true),block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),mid(tx(v,z:15pt,b:true))))
      #pad(x:45pt)[
        #row([办学单位：],[华南理工大学继续教育学院])
        #v(12pt)
        #row([届 ● 专业：],[#m("cohort") #m("major")])
        #v(12pt)
        #row([学　生：],[#authors.join("、") #if has(m("admission_id")){[(#m("admission_id"))]}])
        #v(12pt)
        #row([指导教师：],m("advisor"))
        #v(12pt)
        #row([提交日期：],if has(m("submission_date")){m("submission_date")}else{[年　　月　　日]})
      ]
      #v(24pt)
    ]
    let declaration(k,x,both:false)=page[
      #v(108pt)
      #mid(tx(k,z:18pt,f:zh-sans,b:true))
      #v(1pt)
      #set par(leading:38pt,spacing:38pt,first-line-indent:(amount:24pt,all:true),justify:true)
      #x
      #v(17pt)
      #mid([作者签名：#sig() #if both{[　导师签名：#sig()]}])
      #v(3pt)
      #align(right,flat([日期： #box(width:41pt,line(length:100%,stroke:.45pt))年 #box(width:25pt,line(length:100%,stroke:.45pt))月 #box(width:25pt,line(length:100%,stroke:.45pt))日]))
    ]
    declaration([学位论文原创性声明],[本人郑重声明：所呈交的学位论文是本人在导师指导下进行的研究工作所取得的研究成果，除了文中已经注明引用的内容外，论文中不包含其他个人或集体已经发表或撰写过的研究成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律后果完全由本人承担。])
    declaration([学位论文授权使用声明],[本人完全了解华南理工大学有关保留和使用学位论文的规定，即学位论文所涉及的知识产权属于华南理工大学。学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以采用影印、缩印或其它复制手段保存、汇编学位论文。（保密的学位论文在解密后遵守此规定）],both:true)
  }
  let front=<scutce-front>
  let main=<scutce-main>
  let dest=<scutce-outline>
  let folio(p)={
    let first=query(front).first().location().page()
    let body=query(main).first().location().page()
    if p < body{numbering("I",p - first + 1)}else{str(p - body + 1)}
  }
  set page(footer:context place(bottom,dy:-15mm,block(width:100%,mid(tx(folio(here().page()),z:10.5pt,f:latin-serif)))),footer-descent:0pt)
  [#metadata(none)<scutce-front>]
  let hnum(..a)={let n=a.pos();if n.len()==1{numbering("第一章",n.first())}else{numbering("1.1",..n)}}
  let print-num(e)=if e.numbering!=none{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
  let short-head(x,z:22pt,f:zh-sans)={
    show heading:e=>[#metadata(e.location())<scutce-outline>#sec(x,z:z,f:f)]
    heading(x,numbering:none)
  }
  if has(s("abstract")){
    short-head([摘　　要])
    s("abstract")
    if has(m("keywords")){parbreak();flat([#tx([关键词：],f:zh-sans,b:true)#m("keywords").replace(regex("[,，;；]+ *"),"；")])}
    br()
  }
  if has(s("abstract-en")){
    short-head([Abstract],f:latin-serif)
    set text(font:latin-serif)
    s("abstract-en")
    if has(m("keywords_en")){parbreak();flat([#tx([Keywords: ],f:latin-serif,b:true)#m("keywords_en").replace(regex("[,，;；]+ *"),"; ")])}
    br()
  }
  if m("toc",d:true)!=false{
    sec([目　　录])
    {
      show outline.entry:r=>context{
        let e=r.element
        let a=query(dest).find(x=>x.value==e.location())
        if a!=none{
          let l=e.level
          block(width:100%,above:0pt,below:7pt,flat(link(a.location(),[
            #h((l - 1)*12pt)#tx([#print-num(e)#e.body],z:if l==1{14pt}else{12pt},f:if l==1{zh-sans+latin-serif}else{cn})
            #box(width:1fr,repeat([.],gap:1pt))#h(4pt)#folio(a.location().page())
          ])))
        }
      }
      outline(title:none,depth:3)
    }
    br()
  }
  [#metadata(none)<scutce-main>]
  let eq(n)=numbering("（1）",n)
  let app=<scutce-appendix>
  let app-at(loc)=query(app).any(a=>a.location().page() < loc.page() or (a.location().page() == loc.page() and a.location().position().y <= loc.position().y))
  let fig-at(loc,n)=numbering(if app-at(loc){"A-1"}else{"1-1"},counter(heading).at(loc).at(0,default:1),n)
  let fig-num(n)=context fig-at(here(),n)
  set heading(numbering:hnum)
  show heading:e=>context{
    let l=e.level
    if l==1 and e.numbering!=none{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    let x=[#metadata(e.location())<scutce-outline>#print-num(e)#e.body]
    if l==1{sec(x)}
    else{block(width:100%,sticky:true,above:7.8pt,below:7.8pt,flat(tx(x,z:if l==2{15pt}else if l==3{14pt}else{12pt},f:zh-sans,b:true)))}
  }
  show ref:r=>{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      link(r.target,[#e.supplement #fig-at(e.location(),counter(figure.where(kind:e.kind)).at(e.location()).first())])
    }else{r}
  }
  show figure:set align(center)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fig-num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图],numbering:fig-num)
  show figure.caption:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  show figure.caption:set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  set table(stroke:(x,y)=>(top:.55pt,bottom:.55pt,left:if x==0{none}else{.4pt},right:none),inset:(x:3pt,y:3pt))
  let col-lines=(x,y)=>(top:.55pt,bottom:.55pt,left:if x==0{none}else{.4pt},right:none)
  let continuation=(x,y)=>col-lines(x,y)
  show table:t=>if t.stroke==continuation{t}else{context{
    let p=here().position()
    let hdr=t.children.find(x=>x.func()==table.header)
    if hdr==none{t}else{
      let later=context{
        if here().page() > p.page{
          let f=query(figure.where(kind:table)).filter(e=>{
            let q=e.location().position()
            q.page < p.page or (q.page==p.page and q.y<=p.y)
          }).at(-1,default:none)
          if f!=none and f.caption!=none{
            let ch=counter(heading).at(f.location()).at(0,default:1)
            let nb=counter(figure.where(kind:table)).at(f.location()).first()
            block(width:100%,above:0pt,below:0pt,{mid([表 #fig-at(f.location(),nb) #f.caption.body（续）]);v(5pt)})
          }
        }
      }
      let new-head=table.header(table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,later),..hdr.children,repeat:true)
      table(columns:t.columns,inset:t.inset,align:t.align,stroke:continuation,..t.children.map(x=>if x==hdr{new-head}else{x}))
    }
  }}
  set footnote(numbering:"①")
  show footnote.entry:set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:eq,number-align:right+horizon)
  s("body")
  if has(s("bibliography")){br();short-head([参考文献]);render-bib(s("bibliography"),size:12pt,leading:11.4pt,entry-spacing:11.4pt)}
  if has(s("appendix")){
    br();short-head([附录])
    [#metadata(none)<scutce-appendix>]
    counter(heading).update(0)
    set heading(numbering:"A.1")
    set par(justify:false)
    s("appendix")
  }
  if not blind and has(s("acknowledgements")){br();short-head([致谢]);s("acknowledgements")}
}
