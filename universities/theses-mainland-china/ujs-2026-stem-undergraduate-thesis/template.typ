#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let english=m("title_en")
  let zh=latin-serif+zh-serif
  let lead=11.05pt
  let tx(c,size:12pt,face:zh,bold:false)=text(c,font:face,size:size,weight:if bold{"bold"}else{"regular"})
  let black(c,size:16pt)=tx(c,size:size,face:zh-sans)
  let plain(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,plain(c))
  let br()=pagebreak(weak:true)
  let side=(left:25mm,right:20mm,top:25mm,bottom:20mm+27pt)
  set document(title:title,author:names)
  set text(font:zh,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:side,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(left:43pt,right:48.64pt,top:117.72pt,bottom:45pt))[
      #set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      #align(center,image("cover-artwork.png",width:503.64pt,alt:"江苏大学本科毕业设计（论文）"))
      #context{
        let t=block(width:427.64pt,pad(x:0pt)[#mid(black(title,size:22pt))#if has(english){v(2pt);mid(tx(english,size:16pt,face:latin-serif,bold:true))}])
        let f=block(width:503.64pt,pad(left:86.4pt,right:75pt)[
          #for (key,val) in (([学 院 名 称：],m("school")),([专 业 班 级：],m("class_group")),([学 生 姓 名：],names.join("、")),([学 生 学 号：],m("student_id")),([指导教师姓名：],m("supervisor")),([指导教师职称：],m("supervisor_title"))){
            grid(columns:(110pt,1fr),align:(left+top,center+top),
              tx(key,size:14pt),block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),mid(tx(val,size:14pt))))
            v(8.8pt)
          }
        ])
        let needed=calc.max(0pt,measure(t).height+measure(f).height - 242pt)
        v(calc.max(27pt,68pt - needed*.32))
        align(center,t)
        v(calc.max(8pt,92pt - needed*.68))
        align(center,f)
      }
      #v(23pt)
      #mid(tx(if has(m("completion_date")){m("completion_date")}else{[年　　月]}))
    ]
  }
  let frontmark=<ujs-front>
  let bodymark=<ujs-main>
  let labelmark=<ujs-section>
  let folio(p)={
    let q=query(bodymark).first().location().page()
    let f=query(frontmark).first().location().page()
    if p>=q{str(p - q + 1)}else{numbering("I",p - f + 1)}
  }
  let header-label(p)=query(labelmark).filter(x=>x.location().page()<=p).at(-1,default:none)
  let school=[江苏大学本科毕业设计（论文）]
  let set-title(x)=[#metadata(x)<ujs-section>]
  let footer=context place(bottom,dy:-61pt,block(width:100%,mid(tx(folio(here().page()),size:9pt,face:latin-serif))))
  let flush-head(l,r)=plain(grid(columns:(1fr,auto),align:left,tx(l,size:8.5pt),tx(r,size:8.5pt)))
  let header=context{
    let p=here().page()
    let b=query(bodymark).first().location().page()
    let h=header-label(p)
    let cap=if p < b and h!=none{h.value}else{[]}
    let edge=if cap==[原创性声明]{-7.9pt}else{0pt}
    place(top,dy:43.7pt,pad(x:edge,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),flush-head(cap,school))))
  }
  set page(header:header,footer:footer,header-ascent:0pt,footer-descent:0pt)
  [#metadata(none)<ujs-front>]
  if not blind{
    set-title([原创性声明])
    pad(x:-7.9pt)[
      #set text(size:14pt)
      #set par(leading:17.2pt,spacing:17.2pt,first-line-indent:(amount:2em,all:true))
      #v(70pt)
      #mid(black([毕业设计（论文）原创性声明],size:16pt))
      #v(30.8pt)
      本人郑重声明：所提交的毕业设计（论文），是本人在导师指导下，独立#linebreak(justify:true)进行研究工作所取得的成果。

      除文中已注明引用的内容外，本毕业设计（论文）不包含任何其他个人或#linebreak(justify:true)集体已经发表或撰写过的作品成果。对本研究做出过重要贡献的个人和集体，#linebreak(justify:true)均已在文中以明确方式标明并表示了谢意。
      #v(62.4pt)
      #pad(left:295pt)[
        #plain([论文作者签名：])
        #v(0pt)
        #plain([日期：#h(27pt)年#h(21pt)月#h(21pt)日])
      ]
    ]
    br()
  }
  let keywords(k,l,en:false)=if has(m(k)){
    v(16pt)
    plain([#l#tx(m(k).replace(regex("[,，;；]\\s*"),if en{"; "}else{"；"}),face:if en{latin-serif}else{zh})])
  }
  let titled-abstract(body,l,en:false)=[#l#body]
  if has(s("abstract")){
    set-title([摘要])
    v(11pt)
    mid(black(title))
    if not blind{
      v(13pt)
      block(width:100%,plain(grid(
        columns:(1fr,1fr),column-gutter:16pt,row-gutter:5pt,align:center+top,
        tx([专业班级：#m("class_group")]),tx([学生姓名：#names.join("、")]),
        tx([指导教师：#m("supervisor")]),tx([职　　称：#m("supervisor_title")]))))
    }
    v(12pt)
    {set par(leading:lead,spacing:lead);titled-abstract(s("abstract"),black([摘要：],size:14pt))}
    keywords("keywords",black([关键词：],size:14pt))
    br()
  }
  if has(s("abstract-en")){
    set-title([ABSTRACT])
    mid(tx(english,size:14pt,face:latin-serif,bold:true))
    v(12pt)
    {set text(font:latin-serif);set par(first-line-indent:(amount:1em,all:true));titled-abstract(s("abstract-en"),[ #tx([ABSTRACT],face:latin-serif,bold:true)#h(.35em)],en:true)}
    keywords("keywords_en",[ #tx([KEY WORDS:],face:latin-serif,bold:true)#h(.35em)],en:true)
    br()
  }
  let loc=<ujs-heading-dest>
  let ap=<ujs-appendix-dest>
  let nums(..a)={
    let ar=a.pos()
    if ar.len()>3{numbering("(1)",ar.last())}else{ar.map(str).join(".")}
  }
  let is-intro(it)=it.level==1 and it.body==[引言]
  let count-h(it)=counter(heading).at(it.location())
  let head-no(it)=if it.numbering==none or is-intro(it){[]}else{context [#numbering(nums,..count-h(it))#h(.6em)]}
  let tb=figure.where(kind:table)
  let pic=figure.where(kind:image)
  let eq=math.equation.where(block:true)
  let occurs(a,b)=a.page < b.page or (a.page==b.page and a.y < b.y)
  let numbered(sel,i,pos)={
    let a=query(ap).filter(x=>occurs(x.location().position(),pos)).at(-1,default:none)
    if a==none{str(i)}else{
      let k=query(sel).filter(x=>occurs(x.location().position(),a.location().position())).len()
      numbering("A",a.value.i)+str(i - k)
    }
  }
  context if query(heading).any(h=>h.outlined and h.level<=3){
    set-title([目录])
    mid(black([目　录],size:22pt))
    v(10pt)
    {
      show outline.entry:e=>context{
        let entry=e.element
        let ap-h=query(ap).find(x=>x.value.h==entry.location())
        let main-h=query(loc).find(x=>x.value==entry.location())
        let dest=if ap-h!=none{ap-h.location()}else if main-h!=none{main-h.location()}else{entry.location()}
        let c=if ap-h!=none{[附录 #numbering("A",ap-h.value.i)　#oni-app-visible(entry.body)]}else{[#head-no(entry)#entry.body]}
        block(width:100%,above:0pt,below:if entry.level==1{8pt}else{5pt},
          plain(link(dest,[#h(24pt*(entry.level - 1))#(if entry.level==1{black(c,size:14pt)}else{tx(c)})#h(4pt)#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#folio(dest.page())])))
      }
      outline(title:none,depth:3)
    }
    br()
  }
  let lead-page(l)={
    set-title(l)
    show heading:it=>block(width:100%,above:0pt,below:12pt,sticky:true,mid(black([#metadata(it.location())<ujs-heading-dest>#it.body],size:18pt)))
    heading(l,numbering:none)
  }
  if m("figure_lists",d:false)==true{
    context{
      let pics=query(pic).filter(x=>x.caption!=none)
      let tables=query(tb).filter(x=>x.caption!=none)
      if pics.len()+tables.len()>0{
        lead-page([插图和附表清单])
        for (series,sel,label,cap) in ((pics,pic,[图],[插图清单]),(tables,tb,[表],[附表清单])){
          if series.len()>0{
            mid(black(cap,size:16pt))
            v(10pt)
            for f in series{
              let p=f.location().position()
              let n=numbered(sel,counter(sel).at(f.location()).first(),p)
              block(width:100%,above:0pt,below:5pt,plain(link(f.location(),[
                #label#n#h(1em)#f.caption.body#h(4pt)#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#folio(p.page)
              ])))
            }
            v(12pt)
          }
        }
        br()
      }
    }
  }
  if has(s("symbols")){
    lead-page([注释表])
    s("symbols")
    br()
  }
  [#metadata(none)<ujs-main>]
  set heading(numbering:nums)
  let hd(it,l)=block(width:100%,sticky:true,above:if l==1{0pt}else if l==4{11.5pt}else{23.05pt},below:if l==1{24pt}else if l==4{11.5pt}else{23.05pt},
    if l==1{mid(black(it,size:18pt))}else{plain(tx(it,size:if l==2{14pt}else{12pt},bold:true))})
  show heading:it=>{
    if it.level==1 and it.numbering!=none{
      context{if counter(heading).at(it.location()).first() > 1 or has(s("introduction")){br()}}
    }
    if it.level==1{v(40pt,weak:false)}
    hd([#metadata(it.location())<ujs-heading-dest>#head-no(it)#(if it.body==[引言]{[引　言]}else{it.body})],it.level)
  }
  show figure:set align(center)
  show tb:set figure(numbering:i=>numbered(tb,i,here().position()),supplement:[表])
  show pic:set figure(numbering:i=>numbered(pic,i,here().position()),supplement:[图])
  show tb:set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:i=>[(#numbered(eq,i,here().position()))],number-align:right+horizon)
  set table(align:center+horizon)
  let frame=(x,y)=>none
  show table:t=>if t.stroke==frame{t}else{
    let h=t.children.find(x=>x.func()==table.header)
    let content=if h==none{(table.hline(stroke:.8pt),..t.children)}else{
      let header=table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.55pt),repeat:true)
      t.children.map(x=>if x==h{header}else{x})
    }
    table(columns:t.columns,inset:t.inset,align:t.align,stroke:frame,..content,table.hline(stroke:.8pt))
  }
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  let circle(n)=if n <= 20{str.from-unicode(0x245f+n)}else{str(n)}
  set footnote(numbering:circle)
  set footnote.entry(clearance:10mm,gap:6pt,indent:1em,separator:line(length:30%,stroke:1pt))
  show footnote.entry:set text(size:9pt)
  let section(l,c)={br();heading(l,numbering:none);c}
  if has(s("introduction")){let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{set heading(numbering:none);intro-content}else{heading([引言],numbering:none);intro-content}}
  let body=s("body")
    let unnumbered-parent=false
    for it in body.at("children",default:(body,)){
      if it.func()==heading{
        if it.depth==1{unnumbered-parent=it.body==[引言]}
        if unnumbered-parent{{set heading(numbering:none);it}}else{it}
      }else{it}
    }
  if has(s("conclusion")){section([结论],s("conclusion"))}
  if has(s("bibliography")){section([参考文献],render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead))}
  if not blind and has(s("acknowledgements")){section([致谢],s("acknowledgements"))}
  if has(s("appendix")){
    br()
    let a=counter("ujs-app")
    set heading(numbering:none)
    show heading.where(level:1):it=>{
      context {if a.get().first()>0{br()}}
      a.step()
      hd(context[#metadata((h:it.location(),i:a.get().first()))<ujs-appendix-dest>附录 #a.display("A")　#oni-app-visible(it.body)],1)
    }
    let ax=if s("appendix").func()==[].func(){s("appendix").children}else{(s("appendix"),)}
    let k=ax.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if k==none{heading(level:1,numbering:none,oni-bare-app-cn);s("appendix")}else{
      let prefix=ax.slice(0,k)

      ax.at(k);prefix.join();ax.slice(k+1).join()
    }
  }
}
