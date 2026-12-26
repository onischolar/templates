#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let title=m("title")
  let name=m("author")
  let anonymous=m("is_blind")==true
  let br()=pagebreak(weak:true)
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let hfont(x,size:15pt,bold:true)=text(font:zh-sans,size:size,weight:if bold{"bold"}else{"regular"},x)
  let roman=<hbfs-toc>
  let arabic=<hbfs-arabic>
  let marker(x)=[#metadata(none)#x]
  let noindent=(amount:0pt,all:true)
  set document(title:title,author:if anonymous or name==""{()}else{(name,)})
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),header:none,footer:none)
  set text(size:12pt,font:zh-serif,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(first-line-indent:(amount:24pt,all:true),leading:12.45pt,spacing:12.45pt,justify:true)
  show raw.where(block:true):oni-raw-block
  if not anonymous{
    page(context {
      let cover(scale)=[
      #set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      #grid(columns:(184.9pt,1fr),align:(left, right+horizon),
        box(width:100%,stroke:.8pt,inset:(y:6pt),mid(hfont([#m("graduation_year") 届普通本科毕业论文（设计）],size:10.5pt,bold:false))),
        text(size:10pt)[存档编号：#m("archive_number")])
      #v(40pt * scale)
      #mid(image("assets/cover-mark.svg",width:395.55pt))
      #v(51pt * scale)
      #move(dx:-20pt,block(width:100%,mid(hfont([本科毕业论文（设计）],size:36pt,bold:false))))
      #v(98pt * scale)
      #let lined(x,size:15pt)=block(width:100%,stroke:(bottom:.8pt),inset:(bottom:2pt),mid(text(size:size,weight:"bold",x)))
      #pad(left:62pt,right:55.4pt,grid(columns:(75pt,1fr),align:top,
        hfont([题目：],size:24pt),lined({
          show regex("[A-Za-z0-9]+"):it=>text(font:latin-serif,size:14pt,it)
          [#title]
        },size:18pt)))
      #v(46pt * scale)
      #for (lab,val) in (
        ([专　业：],m("major")),([系（部）：],m("school")),([年　级：],m("cohort")),
        ([学　号：],m("student_id")),([姓　名：],name),([指导教师：],m("supervisor")),([职　称：],m("supervisor_rank")),
      ){
        pad(left:62pt,right:55.4pt,grid(columns:(75pt,1fr),align:top,hfont(lab,size:15pt),lined([#val])))
        v(14.5pt * scale)
      }
      ]
      let natural=measure(cover(1),width:155mm).height
      let scale=if natural>242mm{calc.max(.35,1 - (natural - 242mm + 1pt)/336.5pt)}else{1}
      cover(scale)
    })
    page(margin:(x:31.75mm,y:25.4mm))[
      #v(7.65pt)
      #mid(text(font:zh-serif,size:15.5pt,weight:"bold")[毕业论文（设计）原创性声明])
      #v(5.05pt)
      #set par(first-line-indent:(amount:24pt,all:true),leading:34.8pt,spacing:11.4pt)
      本人声明：所呈交的毕业论文（设计）是本人在老师指导下独立进行研究所取得的研究成果。尽我所知，除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的成果作品。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。
      #v(55.75pt)
      #move(dx:5.5pt,block(width:100%,align(right,plain([作者签名：#if m("integrity_signature")==""{box(width:105pt)}else{box(image("/"+m("integrity_signature").trim("/",at:start))) }]))))
      #v(15.95pt)
      #align(right,plain([#if m("integrity_date")==""{[　　年　　月　　日]}else{[#m("integrity_date")]}]))
    ]
  }
  let hline()=place(top+left,dy:55pt,line(length:100%,stroke:.5pt))
  let header()=[
    #place(top,dy:44pt,block(width:100%,mid(text(size:9pt)[湖北经济学院法商学院本科毕业论文（设计）])))
    #hline()
  ]
  let folio()=context{
    let a=query(arabic);let r=query(roman);let n=here().page()
    let lab=if a.len()>0 and n>=a.first().location().page(){str(n - a.first().location().page()+1)}
            else if r.len()>0 and n>=r.first().location().page(){numbering("I",n - r.first().location().page()+1)}
    if lab!=none{move(dy:11.2pt,block(width:100%,mid(text(font:latin-serif,size:9pt,lab))))}
  }
  set page(header:header(),header-ascent:0pt,footer:folio(),footer-descent:0pt)
  let numbers(..n)={
    let a=n.pos()
    let f=("一、","（一）","1、","1）","（1）").at(calc.min(4,a.len()-1))
    numbering(f,a.last())
  }
  if m("toc")!=false{
    marker(roman)
    mid(hfont([目　录]))
    v(15pt)
    set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
    show outline.entry:e=>context{
      let item=e.element
      let here-p=item.location().page()
      let first=query(arabic).first().location().page()
      let pfx=if item.numbering==none{[]}else{numbering(item.numbering,..counter(heading).at(item.location()))}
      let lead=[#pfx#item.body]
      if item.level==1{
        show regex("[A-Za-z0-9]+"):it=>text(font:latin-serif,size:14pt,weight:"bold",it)
        lead=hfont(lead,size:12pt)
      }
      block(width:100%,link(item.location(),[#lead#box(width:1fr,repeat(text(size:10.5pt,font:latin-serif)[.],gap:.35pt))#(here-p - first+1)]))
    }
    outline(title:none,depth:2)
    br()
  }
  marker(arabic)
  let special(x,english:false)={
    show heading.where(level:1):it=>mid(if english{text(font:latin-serif,size:15pt,weight:"bold",it.body)}else{hfont(it.body)})
    heading(numbering:none,x)
    v(7pt)
  }
  let summary(k,kw,l,tag,english:false)=if has(k){
    special(l,english:english)
    set text(font:if english{latin-serif}else{zh-serif})
    s(k)
    if m(kw)!=""{
      v(8pt)
      let delim=if english{", "}else{"；"}
      let words=m(kw).replace(regex("[;；,，] *"),delim)
      plain([#(if english{text(weight:"bold",tag)}else{hfont(tag,size:12pt)})#words])
    }
    br()
  }
  summary("abstract","keywords",[摘　要],[关键词：])
  summary("abstract-en","keywords_en",[ABSTRACT],[Keywords: ],english:true)
  set heading(numbering:numbers)
  show heading:it=>{
    let level=it.level
    let tx=if level<=2{hfont(it,size:if level==1{15pt}else{14pt})}
           else{text(size:12pt,weight:if level==3{"bold"}else{"regular"},font:zh-serif,it)}
    block(width:100%,above:12.45pt,below:9pt,pad(left:24pt,plain(tx)))
  }
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-fangsong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(stroke:(x,y)=>(top:if y==0{1.5pt}else{none},bottom:if y==0{.75pt}else{none}),align:center+horizon)
  let no-stroke=(x,y)=>none
  show table:tab=>if tab.stroke==no-stroke{tab}else{context{
    let pg=here().page()
    let h=tab.children.find(x=>x.func()==table.header)
    if h!=none{
      let label=context{
        if here().page()>pg{
          let fs=query(figure.where(kind:table)).filter(f=>f.location().page()<=pg)
          if fs.len()>0{
            let f=fs.last()
            let seq=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
            align(right,plain(text(font:zh-fangsong,size:10.5pt,weight:"bold")[续表#seq]));v(4pt)
          }
        }
      }
      let hd=table.header(table.cell(colspan:tab.columns.len(),inset:0pt,label),table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.75pt),repeat:true)
      table(columns:tab.columns,align:tab.align,inset:tab.inset,stroke:no-stroke,..tab.children.map(x=>if x==h{hd}else{x}),table.hline(stroke:1.5pt))
    }else{block(breakable:true,stroke:(bottom:1.5pt),tab)}
  }}
  set math.equation(number-align:right+horizon,numbering:"(1)")
  let body=s("body")
  if has("body"){v(11.1pt)}
  let flow(xs)=if xs.len()>0{context{
    let ch=counter(heading).get().first()
    let n(i)=str(ch)+"-"+str(i)
    show figure.where(kind:image):set figure(numbering:n,supplement:[图])
    show figure.where(kind:table):set figure(numbering:n,supplement:[表])
    xs.join()
  }}
  let group=()
  for x in if body.func()==[].func(){body.children}else{(body,)}{
    if x.func()==heading and x.at("depth",default:1)==1{
      flow(group)
      group=()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      x
    }else{group.push(x)}
  }
  flow(group)
  let end(name,body)={
    br()
    show heading.where(level:1):it=>mid(hfont(it.body))
    heading(numbering:none,name)
    v(7pt)
    body
  }
  if not anonymous and has("acknowledgements"){end([致　谢],s("acknowledgements"))}
  if has("bibliography"){end([参考文献],render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:3.6pt,hanging-indent:18pt))}
  if has("appendix"){end([附　录],{show heading:set heading(numbering:none,outlined:false);s("appendix")})}
}
