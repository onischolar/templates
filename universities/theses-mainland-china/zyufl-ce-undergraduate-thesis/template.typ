#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,default:"")={let x=meta.at(k,default:default);if x==none{default}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],[ ],none,"")
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let en=m("title_en")
  let zh-lab=[摘#h(2em)要]
  let en-lab=[ABSTRACT]
  let toc-mark=<zyufl-toc>
  let school=[浙江越秀外国语学院高等学历继续教育]
  let kind=[本科毕业论文（设计）]
  let margins=(left:25mm,right:20mm,top:25mm,bottom:25mm)
  let body-leading=11.4pt
  let br()=pagebreak(weak:true)
  let clear(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,clear(x))
  let cn(x,size:12pt,weight:"regular",font:zh-serif)=text(x,size:size,font:font+latin-serif,weight:weight)
  let h1(x)=cn(x,size:16pt,font:zh-sans,weight:"bold")
  let mark(l)=[#metadata(none)#l]
  let z=<zyufl-cnsum>
  let e=<zyufl-ensum>
  let fm=<zyufl-first>
  let bm=<zyufl-main>
  let indent=2em
  set document(title:title,author:names)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:indent,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  let subtitle=m("subtitle")
  let user-title=if has(subtitle){[#title#linebreak()——#subtitle]}else{title}
  let signing-date=[日期：　　　年　　月　　日]
  if not blind{
    page(margin:(..margins,top:86.5pt,bottom:103.3pt))[
      #set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      #mid(image("zyufl-cover-mark.png",width:467.55pt,height:90.1pt,fit:"stretch"))
      #v(34.2pt)
      #mid(cn([高等学历继续教育],size:36pt,font:zh-sans,weight:"bold"))
      #v(6.8pt)
      #mid(cn(kind,size:36pt,font:zh-sans,weight:"bold"))
      #v(39pt)
      #mid(cn([（#if has(m("graduation_year")){m("graduation_year")}else{[　　　]} 届）],size:22pt,font:zh-sans,weight:"bold"))
      #v(1fr)
      #let cv(x)=if has(x){cn(x,size:16pt)}else{[]}
      #let rws=(
        ([论文题目],user-title,16.5pt),
        ([学　　院],m("college"),9.4pt),
        ([专　　业],m("major"),9.4pt),
        ([班　　级],m("class_name"),9.4pt),
        ([学　　号],str(m("student_id")),9.4pt),
        ([学生姓名],names.join("、"),9.4pt),
        ([指导教师],m("supervisor"),9.4pt),
        ([合作导师],m("co_supervisor"),9.4pt),
        ([日　　期],if has(m("completion_date")){m("completion_date")}else{[　　年　月　日]},0pt)
      )
      #pad(left:104pt,right:40pt)[
        #for (lab,vv,sp) in rws{
          grid(columns:(80pt,1fr),align:(left+top,left+top),cn(lab,size:16pt,weight:"bold"),if has(vv){underline(cv(vv))}else{[]})
          v(sp)
        }
      ]
    ]
    let decl(label,contents)=page[
      #set par(leading:14pt,spacing:14pt,first-line-indent:(amount:2em,all:true))
      #v(2pt)
      #mid(cn(school,size:24pt))
      #v(49.1pt)
      #mid(cn(kind,size:24pt))
      #v(49.1pt)
      #mid(cn(label,size:24pt))
      #v(35pt)
      #contents
    ]
    decl([原创性声明],[
      #set text(size:16pt,font:zh-serif)
      #block[#set par(leading:30.8pt,spacing:30.8pt)
      本人郑重声明：所呈交的本科毕业论文（设计）《#title》，是本人在导师的指导下，独立进行研究取得的成果。除文中已经注明引用的内容外，本论文不包括个人或集体已经发表或撰写过的作品成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果，并承诺因本声明而产生的法律结果由本人承担。]
      #v(18pt)
      #align(right,clear([论文作者：（签名）　　　　　　　]))
      #v(24pt)
      #align(right,clear(signing-date))
    ])
    decl([使用授权声明],[
      #set text(size:16pt,font:zh-serif)
      #block[#set par(leading:30.8pt,spacing:30.8pt)
      本人完全了解学校有关保留、使用毕业论文（设计）的规定，同意浙江越秀外国语学院保留并向国家有关部门或机构送交毕业论文（设计）的书面版和电子版，允许论文被查阅和借阅。本人授权浙江越秀外国语学院将本论文（设计）的全部或部分内容编入有关数据库进行检索，可以釆用影印、缩印或扫描等方式保存和汇编本论文（设计）。]
      #v(9pt)
      #let boxmark(check)=box(width:9pt,height:9pt,stroke:.6pt,if check{align(center,text([✓],font:zh-sans,size:8pt))}else{[]})
      #set text(size:14pt)
      #clear([
        本论文属于
        #parbreak()
        保 密 #boxmark(m("access")=="restricted")，在#if has(m("release_year")) and m("access")=="restricted"{m("release_year")}else{[　　]}年解密后适用本授权书。
        #parbreak()
        不保密 #boxmark(m("access")=="public")
      ])
      #v(11pt)
      #clear(grid(columns:(1fr,1fr),[论文作者签名：],[指导教师签名：]))
      #v(14pt)
      #clear(grid(columns:(1fr,1fr),signing-date,signing-date))
    ])
  }
  let phase(p)=context{
    let body=query(bm).first().location().page()
    let toc=query(toc-mark).at(0,default:none)
    let start=query(fm).first().location().page()
    if p>=body{str(p - body + 1)}
    else if p>=start and (toc==none or p < toc.location().page()){numbering("I",p - start + 1)}
    else{""}
  }
  set page(header:none,footer-descent:0pt,
    footer:place(bottom,dy:-45pt,context{block(width:100%,mid(text(phase(here().page()),font:latin-serif,size:9pt)))})
  )
  mark(fm)
  let abs(k,l,label,key,anchor,english:false)={
    if has(s(k)){
      mark(anchor)
      if english and has(en){mid(text(upper(en),size:22pt,font:latin-serif,weight:"bold"))}
      if not english and has(title){mid(cn(user-title,size:24pt,font:zh-sans))}
      v(25pt)
      mid(cn(l,size:14pt,font:if english{latin-serif}else{zh-serif},weight:"bold"))
      v(15pt)
      {
        set text(font:if english{latin-serif}else{latin-serif+zh-serif})
        s(k)
      }
      let kw=m(key)
      if has(kw){
        let sep=if english{"; "}else{"；"}
        let words=kw.replace(regex("[,，;；]\s*"),sep)
        v(8pt)
        clear([#cn(label,font:zh-sans,weight:"bold") #text(words,font:if english{latin-serif}else{latin-serif+zh-serif})])
      }
      br()
    }
  }
  abs("abstract",zh-lab,[关键词],"keywords",z)
  abs("abstract-en",en-lab,[KEY WORDS],"keywords_en",e,english:true)
  let folio(loc)={
    let p=loc.page()
    let f=query(fm).first().location().page()
    let b=query(bm).first().location().page()
    if p >= b{str(p - b + 1)}else{numbering("I",p - f + 1)}
  }
  let toc-line(loc,content,inset:0pt)=block(width:100%,above:0pt,below:0pt,
    grid(columns:(1fr,0pt),align:(left+horizon,horizon),
      clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)])),box(width:0pt,height:30pt)))
  let skip(h)=h.body in ([引言],[引 言],[引　言],[绪论],[序言])
  let no-chapter(h)=h.numbering==none or (h.level==1 and skip(h))
  let position-before(a,b) = a.page < b.page or (a.page==b.page and a.y < b.y)
  let chap-count(loc)=query(heading.where(level:1)).filter(h=>not no-chapter(h) and not position-before(loc.position(),h.location().position())).len()
  let china(..nums)={
    let k=nums.pos()
    if k.len()==1{[#numbering("一",k.last())、]}
    else if k.len()==2{[（#numbering("一",k.last())）]}
    else if k.len()==3{[#(k.last()).]}
    else{[#(k.last())）]}
  }
  let prefix(it)=if no-chapter(it){[]}else{context{
    let loc=it.location()
    if it.level==1{[#numbering("一",calc.max(1,chap-count(loc)))、]}
    else{numbering(it.numbering,..counter(heading).at(loc))}
  }}
  if m("toc",default:true)!=false{
    mark(toc-mark)
    v(10pt)
    mid(cn([目录],size:22pt,font:zh-sans,weight:"bold"))
    v(25pt)
    context {
      for (anchor,label) in ((z,[摘　要]),(e,en-lab)){
        let item=query(anchor).at(0,default:none)
        if item!=none{toc-line(item.location(),label)}
      }
    }
    {
      show outline.entry:it=>context{
        let hd=it.element
        let loc=hd.location()
        let printed=query(<zyufl-heading-position>).find(m=>m.value.source==loc)
        let dest=if printed==none{loc}else{printed.location()}
        let label=prefix(hd)+h(5pt)
        toc-line(dest,[#label#hd.body],inset:(hd.level - 1)*24pt)
      }
      outline(title:none,depth:3)
    }
    br()
  }
  mark(bm)
  set heading(numbering:china)
  show heading:it=>{
    if it.level==1{
      if not no-chapter(it){context{ if chap-count(it.location())>1{br()} }}
      block(width:100%,sticky:true,above:body-leading,below:0pt,mid(h1([
        #context [#metadata((source:it.location(),idx:if no-chapter(it){0}else{chap-count(it.location())}))<zyufl-heading-position>]
        #prefix(it)#it.body
      ])))
    }else{
      block(width:100%,sticky:true,above:body-leading,below:0pt,clear(cn([#h(24pt)#prefix(it)#it.body],size:if it.level==2{14pt}else{12pt},font:zh-sans,weight:if it.level==2{"bold"}else{"regular"})))
    }
  }
  let c-no(sel,n)={
    let pos=here().position()
    let chap=query(<zyufl-heading-position>).filter(h=>h.value.idx > 0 and position-before(h.location().position(),pos)).at(-1,default:none)
    let cn=if chap==none{1}else{chap.value.idx}
    let base=if chap==none{0}else{query(sel).filter(e=>position-before(e.location().position(),chap.location().position())).len()}
    [#(cn)-#(n - base)]
  }
  let eq=math.equation.where(block:true)
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:n=>c-no(tab,n),supplement:[表])
  show figure.where(kind:image):set figure(numbering:n=>c-no(pic,n),supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:center+horizon,stroke:(x,y)=>(top:if y==0{1.1pt},bottom:if y==0{0.6pt}))
  let continuation=(x,y)=>none
  show table:t=>if t.stroke==continuation{t}else{context{
    let first=here().position()
    let hdr=t.children.find(x=>x.func()==table.header)
    if hdr==none{block(breakable:true,stroke:(bottom:1.1pt),t)}else{
      let later=context{
        if here().page()>first.page {
          let f=query(tab).filter(x=>not position-before(first,x.location().position())).at(-1,default:none)
          if f!=none{
            let pos=f.location().position()
            let chap=query(<zyufl-heading-position>).filter(h=>h.value.idx>0 and position-before(h.location().position(),pos)).at(-1,default:none)
            let x=if chap==none{1}else{chap.value.idx}
            let base=if chap==none{0}else{query(tab).filter(e=>position-before(e.location().position(),chap.location().position())).len()}
            let n=counter(tab).at(f.location()).first()
            align(right,clear(cn([续表#(x)-#(n - base)],size:10.5pt)));v(4pt)
          }
        }
      }
      let header=table.header(table.cell(colspan:t.columns.len(),inset:(x:1pt,y:0pt),stroke:none,later),table.hline(stroke:1.1pt),..hdr.children,table.hline(stroke:.6pt),repeat:true)
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:continuation,..t.children.map(x=>if x==hdr{header}else{x}),table.hline(stroke:1.1pt))
    }
  }}
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#c-no(eq,n))],number-align:right+horizon)
  set footnote.entry(separator:line(length:32%,stroke:.5pt),clearance:6pt)
  show footnote.entry:set text(size:9pt)
  show math.equation.where(block:true):set align(left)
  let content-body=s("body")
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=skip(item)}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);item}}else{item}
      }else{item}
    }
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:12pt,leading:body-leading,entry-spacing:body-leading))}
  if not blind and has(s("acknowledgements")){part([谢辞],s("acknowledgements"))}
  if has(s("appendix")){part([附录],{set heading(numbering:none,outlined:false); s("appendix")})}
}
