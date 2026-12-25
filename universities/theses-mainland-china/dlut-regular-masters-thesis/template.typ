#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let ns=if b{()}else{meta.authors.map(x=>x.name)}
  let a=ns.join("、")
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let kai=zh-kai
  let geo=(paper:"a4",margin:(x:27mm,top:41mm,bottom:35mm))
  let new()=pagebreak(weak:true)
  let odd()={
    [#metadata(none)<dlut-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<dlut-after>]
  }
  let blank(i)=query(<dlut-before>).zip(query(<dlut-after>)).any(((a,b))=>a.location().page() < i and i < b.location().page())
  let clean(x)=page(..geo,header:none,footer:none,numbering:none,x)
  let pieces(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let c(x,n:12pt,f:face,w:"regular")=block(width:100%,align(center,{
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let value(x)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),c(x,n:15pt))
  let row(k,x)=(text(k,size:15pt),value(x))
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  if not b and p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,));clean([])}
  clean({
    v(10pt);c([硕士学位论文],n:24pt,w:"bold")
    v(49pt);c(meta.title,n:22pt,f:hei,w:"bold")
    if g("title_en")!=""{v(8pt);c(g("title_en"),n:16pt,f:latin-serif,w:"bold")}
    v(121pt)
    let x=if b{(row([学科、专业:],g("field")),)}else{(
      row([作者姓名:],a),row([学　　号:],p("student_id")),row([指导教师:],p("supervisor")),
      row([学科、专业:],g("field")),row([答辩日期:],p("defense_date")))}
    align(center,grid(columns:(96pt,170pt),row-gutter:10pt,align:left+horizon,..x.flatten()))
    v(41pt);c([大连理工大学],n:18pt,f:kai,w:"bold")
    v(6pt);c([Dalian University of Technology],n:12pt,f:latin-serif)
  })
  if not b{
    clean([])
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{clean({
      v(5pt);c([学位论文原创性申明],n:18pt,f:hei,w:"bold");v(26pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经指明引用的内容外，学位论文不含任何其他个人、法人或者非法人组织已经发表或尚未发表的作品，且学位论文中已经指明作者姓名或者名称、作品名称的内容，不影响该作品的正常使用，也不存在不合理地损害相关权利人的合法权益的任何情形。对学位论文研究做出重要贡献的个人和法人或者非法人组织，均已在论文中以明确方式标明，且不存在任何著作权纠纷。]
      parbreak();[若因声明不实，本人愿意为此承当相应的法律责任。]
      v(11pt);[学位论文题目：#meta.title]
      v(9pt);[作者签名：　　　　　　　　日期：　　年　月　日]
      v(46pt);c([大连理工大学学位论文版权使用授权书],n:18pt,f:hei,w:"bold");v(20pt)
      [本人完全了解大连理工大学有关学位论文知识产权的规定，在校攻读学位期间论文工作的知识产权属于大连理工大学，允许论文被查阅和借阅。学校有权保留论文并向国家有关部门或机构送交论文的复印件和电子版，可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印、或扫描等复制手段保存和汇编本学位论文。]
      v(20pt);[学位论文题目：#meta.title]
      v(9pt);[作者签名：　　　　　　　　日期：　　年　月　日]
      v(7pt);[导师签名：　　　　　　　　日期：　　年　月　日]
    })}
    clean([])
    clean({
      v(5pt);c([硕士学位论文答辩委员会],n:18pt,f:hei,w:"bold");v(60pt)
      set text(size:14pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      [答辩人: #a];v(31pt);[答辩委员会委员:];v(27pt)
      let mem=p("committee").split("\n").filter(x=>x!="")
      grid(columns:(1fr,38%,15%),row-gutter:24pt,align:right+horizon,
        ..mem.enumerate().map(((i,s))=>{
          let k=s.split("|");(k.at(0,default:""),c(k.at(1,default:""),n:14pt),
            if i==0{text([（注：主席）],size:10.5pt)}else{[]})
        }).flatten())
      v(50pt);[答辩日期: #p("defense_date")];v(18pt);[答辩地点: #p("defense_location")]
    });clean([])
  }
  let fol(f)=context if not blank(here().page()){c(counter(page).display(f),n:10.5pt,f:latin-serif)}
  let headline=context if not blank(here().page()){
    let n=counter(page).get().at(0,default:1)
    c(if calc.odd(n){[大连理工大学硕士学位论文]}else{meta.title},n:10.5pt)
  }
  let hnum(..n)=if n.pos().len()>=4{numbering("(1)",n.pos().at(-1,default:1))}else{numbering("1.1",..n.pos())}
  set heading(numbering:hnum)
  show heading:hd=>{
    let l=calc.min(hd.level,4)
    let n=(16pt,14pt,12pt,12pt).at(l - 1)
    let a=(4pt,14pt,13pt,12pt).at(l - 1)
    let z=if l==1{26pt}else{a}
    let t=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(if l < 4{1em}else{.6em})#hd.body]}
    block(width:100%,above:a,below:z,sticky:true,{
      set text(font:if hd.body==[ABSTRACT] or hd.body==[TABLE OF CONTENTS]{latin-serif}else{hei},size:if hd.numbering==none{15pt}else{n},weight:"bold")
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(if hd.numbering==none and l==1{center}else{left},t)
    })
  }
  let body=pieces(slots.body)
  if b and not ("abstract" in slots or "abstract-en" in slots or "symbols" in slots or body.any(chapter)){clean([])}
  set page(..geo,header:headline,header-ascent:14mm,footer:fol("I"),footer-descent:24.7mm,numbering:"I")
  counter(page).update(1)
  let abstract(t,x,en:false)={
    heading(t,numbering:none)
    set text(font:if en{latin-serif}else{face},lang:if en{"en"}else{"zh"});x
    let k=if en{meta.keywords_en_list}else{meta.keywords_list}
    if k.len()>0{block(above:10pt,[#strong(if en{[Key Words: ]}else{[关键词：]})#k.join(if en{"; "}else{"；"})])}
  }
  if "abstract" in slots{abstract([摘要],slots.abstract)}
  if "abstract-en" in slots{odd();abstract([ABSTRACT],slots.at("abstract-en"),en:true)}
  let bib-en=([参考文献],[References])
  let ack-en=([致　　谢],[Acknowledgements])
  let pub-en=([攻读硕士学位期间科研项目及科研成果],[Research Projects and Achievements])
  let outline-en(t)={
    let labels=g("headings_en").split("\n")
    show outline.entry:r=>link(r.element.location(),context{
      let y=r.element;let shown=y.body
      let start=query(<dlut-start>).at(0,default:none)
      if start==none or y.location().page() < start.location().page(){return}
      let mx=query(heading).filter(k=>k.numbering!=none and k.outlined and k.level <= 3)
      let j=mx.position(k=>k.location()==y.location())
      let out=if j!=none{labels.at(j,default:"")}else{""}
      let standard=((bib-en),(ack-en),(pub-en),([摘　要],[ABSTRACT]),([摘要],[ABSTRACT]),([目　　录],[Table of Contents]),([主要符号表],[Nomenclature]),([图目录],[List of Figures]),([表目录],[List of Tables]))
      let alias=standard.find(((x,_))=>x==shown)
      let text-en=if out!=""{out}else if alias!=none{alias.at(1)}else{shown}
      set text(font:latin-serif+zh-serif,size:12pt)
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
      r.indented(r.prefix(),[#text-en#h(.3em)#box(width:1fr,repeat[.])#h(.3em)#r.page()])
    })
    outline(title:t,depth:3,indent:2em)
  }
  if body.any(chapter){
    odd();heading([目　　录],numbering:none)
    show outline.entry:set text(font:face,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
    outline(title:none,depth:3,indent:2em)
    odd();heading([TABLE OF CONTENTS],numbering:none)
    outline-en(none)
    context {
      let figs=figure.where(kind:image)
      let tbls=figure.where(kind:table)
      let fig=query(figs).len()>0
      let tbl=query(tbls).len()>0
      if fig{odd();heading([图目录],numbering:none);outline(title:none,target:figs)}
      if tbl{
        if fig{new()}else{odd()}
        heading([表目录],numbering:none);outline(title:none,target:tbls)
      }
    }
  }
  if "symbols" in slots{odd();heading([主要符号表],numbering:none);slots.symbols}
  odd()
  set page(..geo,header:headline,header-ascent:14mm,footer:fol("1"),footer-descent:24.7mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<dlut-start>]
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  let translated(f,k,t)=context if f.numbering!=none{
    let sel=figure.where(kind:f.kind)
    let j=query(sel).position(x=>x.location()==f.location())
    if j!=none{
      let tr=g(k).split("\n").at(j,default:"")
      if tr!=""{c([#t #numbering(f.numbering,..counter(sel).at(f.location()))#h(1em)#tr],n:10.5pt,f:latin-serif)}
    }
  }
  show figure.where(kind:image):f=>{show figure.caption:x=>[#x#translated(f,"figures_en",[Fig.])];f}
  show figure.where(kind:table):f=>{
    show figure.caption:x=>[#x#translated(f,"tables_en",[Tab.])]
    show table:it=>{
      let hd=it.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or it.children.any(x=>x.func()==table.hline){it}
      else{
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),c([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:it.columns,align:it.align,inset:it.inset,
          table.header(cont,table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:.75pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }
    };f
  }
  set table(align:center+horizon,stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  let render(xs,k,app:false)={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
    let num(i)=numbering(if app{"A.1"}else{"1.1"},k,i)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    set math.equation(numbering:i=>[(#num(i))],number-align:right,supplement:[式])
    xs.join()
  }
  let starts(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let st=starts(body)
  if st.len()==0{render(body,1)}
  else{
    if st.first()>0{render(body.slice(0,st.first()),1)}
    for (i,k) in st.enumerate(){
      if i>0{new()};render(body.slice(k,st.at(i+1,default:body.len())),i+1)
    }
  }
  let sec(t,x)={new();heading(t,numbering:none);x}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) and "bibliography" in slots{
    sec(bib-en.at(0),render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt))
  }
  if "appendix" in slots{
    let xs=pieces(slots.appendix);let st=starts(xs)
    if st.len()==0{sec([附录 A],render(xs,1,app:true))}
    else{
      counter(heading).update(0)
      let appnum(..n)=if n.pos().len()==1{[附录 #numbering("A",..n.pos())]}else{numbering("A.1",..n.pos())}
      for (i,j) in st.enumerate(){
        let sub(x)=if x.func()==heading{labeled(heading(x.body,level:x.depth,numbering:appnum),target:x.at("label",default:none))}else{x}
        let intro=if i==0{xs.slice(0,j)}else{()}
        new()
        if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
        render(((xs.at(j),)+intro+xs.slice(j+1,st.at(i+1,default:xs.len()))).map(sub),i+1,app:true)
      }
    }
  }
  let pub=slots.at(if b{"publications-blind"}else{"publications"},default:none)
  if pub!=none{sec(pub-en.at(0),pub)}
  if not b and "acknowledgements" in slots{sec(ack-en.at(0),slots.acknowledgements)}
}
