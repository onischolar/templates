#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let has(k)=k in slots and slots.at(k)!=[]
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let kids(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let br()=pagebreak(weak:true)
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:26mm,right:26mm))
  let dr=g("doctoral")==true
  let pro=g("professional")==true
  let human=g("humanities")==true
  let dt=if dr{"博士"}else{"硕士"}
  let thesis=[#(dt)学位论文]
  let s=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let title=if g("subtitle")==""{meta.title}else{[#meta.title——#g("subtitle")]}
  let etitle=if g("subtitle_en")==""{g("title_en")}else{[#g("title_en"): #g("subtitle_en")]}
  let cen(x,n:12pt,f:s,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text([#x],size:n,font:f,weight:w)
  })
  let bare(c,fill:none,setup:sheet)=page(..setup,fill:fill,header:none,footer:none,numbering:none,c)
  let cells(xs,d:125pt,n:14pt)=align(center,block(width:91%,grid(
    columns:(d,1fr),column-gutter:11pt,row-gutter:20pt,align:left+top,
    ..xs.map(((t,v))=>(text(t,font:hei,size:n),text([#v],font:zh-kai,size:n))).flatten())))
  let field(t,v)=grid(columns:(72pt,1fr),align:left+bottom,
    text(t,size:10.5pt),block(width:100%,inset:(bottom:0.5pt),stroke:(bottom:.5pt),text([#v],size:10.5pt)))
  let tbook(xs)={
    let typ=if pro{"专业学位"}else{"学术学位"}
    let cb(v,t)=[#box(width:.76em,height:.76em,baseline:0.06em,stroke:.55pt,align(center+horizon,if v{text([✓],size:9pt)}))#h(.23em)#t]
    let eqs=g("equivalent")==true
    let pt=g("part_time")==true
    cen(if dr and not pro{[（学术学位）]}else{
      [（#cb(not eqs and g("part_time")==false,[全日制#typ])　#cb(not eqs and pt,[非全日制#typ])　#cb(eqs,[同等学力])）]
    },n:16pt,f:zh-kai)
    v(1fr);cen(title,n:18pt,f:hei,w:"bold");v(1fr)
    pad(left:if pro{71pt}else{92pt},right:24pt,grid(columns:(148pt,1fr),row-gutter:if pro{12pt}else{13pt},align:left+top,
      ..xs.map(((k,v))=>(text(k,font:s,size:14pt),text([#v],font:zh-kai,size:14pt))).flatten()));v(8mm)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:s,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:10pt,spacing:10pt)
  if b{
    bare({
      v(40mm);cen(thesis,n:26pt,f:zh-kai);v(24mm)
      cells((([论文题目：],title),([学科专业：],g("major")),([专业代码：],g("discipline_code")),
        ([研究方向：],g("research")),([学位类别：],g("blind_degree"))),d:93pt,n:15pt)
      v(26mm)
      let num=g("blind_number").clusters()
      let cols=range(4).map(i=>num.at(i,default:""))+(num.slice(calc.min(4,num.len())).join(),)
      align(center,table(columns:(94pt,22pt,22pt,22pt,22pt,22pt),align:center,inset:(x:1pt,y:6pt),stroke:.55pt,
        text([论文编号：],font:hei),..cols))
    })
  }else{
    let fill=if g("digital_color")==true{
      if g("equivalent")==true{rgb("#f4efc8")}else if dr{rgb("#b7656a")}else if pro{rgb("#d9ead5")}else{rgb("#d7e7f4")}
    }else{none}
    bare(fill:fill,setup:(..sheet,margin:(..sheet.margin,top:24mm)),{
      set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:4pt)
      grid(columns:(118pt,1fr,105pt),
        stack(spacing:3pt,field([中图分类号],g("clc")),field([UDC 分类号],g("udc"))),[],
        stack(spacing:3pt,field([学校代码],p("school_code")),field([密　级],g("confidentiality")),field([学　号],p("student_id"))))
      v(if pro{25mm}else{29mm});align(center,image("cover-logo.png",width:215.76pt));v(22pt)
      cen(dt.clusters().join("　")+"　学　位　论　文",n:26pt,f:zh-kai);v(15pt)
      let md=if pro{([专业学位类别：],g("major"))}else{(if dr{[学科专业：]}else{[专　　　业：]},g("major"))}
      let rs=(if pro{[专业学位领域：]}else{[研 究 方 向：]},g("research"))
      let adv=(if pro{[校内导师姓名、职称：]}else{[导师姓名、职称：]},p("advisor"))
      let co=if pro{(([校外导师姓名、单位：],p("co_advisor")),)}else{()}
      tbook((([学　　　院：],p("college")),md,rs,([学 生 姓 名：],names.join("、")),adv,..co,
        ([答辩委员会主席：],p("chair")),([论文提交日期：],g("date"))))
    })
    bare({
      v(if pro{46mm}else{42mm});cen(etitle,n:18pt,f:latin-serif,w:"bold");v(1fr)
      for z in (if dr{"A dissertation submitted to"}else{"A thesis submitted to"},
        "Yangzhou University","in partial fulfillment of the requirements","for the degree of",
        if pro{g("degree_en")}else{[#if dr{[Doctor]}else{[Master]} of #g("degree_en")]}){
        cen(z,n:15pt,f:latin-serif);v(16pt)
      }
      v(1fr)
      let z=if p("author_en")==""{names.join(", ")}else{p("author_en")}
      for y in ("By",z,[Supervisor: #p("advisor_en")],..if pro{([Co-supervisor: #p("co_advisor_en")],)}else{()},
        g("major_en"),..if pro{()}else{(g("research_en"),)},g("date_en")){
        cen(y,n:16pt,f:latin-serif);v(15pt)
      }
      v(18mm)
    })
    if p("fund")!="" or p("fund_extra")!=""{bare({
      v(14mm);cen(title,n:16pt,w:"bold");v(28mm)
      if p("fund")!=""{[本论文研究得到 #p("fund")（编号：#p("fund_id")）资助。]}
      if p("fund_extra")!=""{par(p("fund_extra"))}
    })}
    if p("signed_declaration")!=""{oni-embed-pdf-pages(p("signed_declaration"))}
    else{page(margin:0pt,header:none,footer:none)[#image("declaration-original.pdf",width:100%,height:100%)]}
  }
  let hn(..a)={
    let ns=a.pos();let k=ns.len();let j=ns.last()
    if k==1{[第#(if human{numbering("一",j)}else{j})章#h(.7em)]}
    else if not human{[#numbering("1.1",..ns)#h(.65em)]}
    else if k==2{[第#numbering("一",j)节#h(.7em)]}
    else if k==3{[#numbering("一",j)、]}else{[（#numbering("一",j)）#h(.3em)]}
  }
  let sec(t,n:16pt,lead:20pt,listed:true,face:s)={
    show heading:it=>block(width:100%,sticky:true,inset:(top:lead),below:20pt,cen(t,n:n,f:face,w:"bold"))
    heading(t,numbering:none,outlined:listed)
  }
  let prefix(it)=if it.numbering==none{[]}else{
    context numbering(it.numbering,..counter(heading).at(it.location()))
  }
  let ruler(c)=block(width:100%,stroke:(bottom:.75pt),inset:(bottom:2pt),cen(c,n:10.5pt))
  let hdr(marker)=context{
    let pos=here().page()
    let base=query(marker).first().location().page()
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=pos and x.location().page()>=base).at(-1,default:none)
    let left=if h==none{[]}else{[#prefix(h)#h.body]}
    let even=if b{thesis}else{[扬州大学#(dt)学位论文]}
    ruler(if calc.even(pos - base + 1){even}else{left})
  }
  let fl(form)=context cen(counter(page).display(form),n:10.5pt,f:latin-serif)
  let chapters=kids(slots.body)
  let front=has("abstract") or has("abstract-en") or has("symbols") or chapters.any(root)
  if front{
    set page(..sheet,header:hdr(<yzu-front>),header-ascent:10mm,footer:fl("I"),footer-descent:7.5mm - 10.5pt,numbering:none)
    counter(page).update(1);[#metadata(none)<yzu-front>]
    if has("abstract"){
      sec([摘　要]);slots.abstract
      if meta.keywords_list.len()>0{v(11pt);block({set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
      br()
    }
    if has("abstract-en"){
      {set text(font:latin-serif)
      sec([Abstract],face:latin-serif);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{
        let items=meta.keywords_en_list.map(x=>{let a=x.clusters();upper(a.first())+lower(a.slice(1).join())})
        v(11pt);block({set par(first-line-indent:0pt);[#strong[Key words: ]#items.join("; ")]})
      }}
      br()
    }
    if has("symbols"){sec([符号说明]);slots.symbols;br()}
    sec([目　录],lead:20pt)
    context{
      let base=query(<yzu-main>).first().location().page()
      set par(first-line-indent:0pt,spacing:0pt,justify:false,leading:8pt)
      for it in query(heading).filter(x=>x.level<=3 and x.outlined){
        let loc=it.location()
        let form=if loc.page() < base{"I"}else{"1"}
        block(width:100%,breakable:false,below:8pt,link(loc,[
          #h((it.level - 1)*2em)#prefix(it)#it.body#h(.4em)#box(width:1fr,repeat[.])#h(.4em)
          #text(numbering(form,counter(page).at(loc).first()),font:latin-serif)
        ]))
      }
    }
    br()
  }
  set page(..sheet,header:hdr(<yzu-main>),header-ascent:10mm,footer:fl("1"),footer-descent:7.5mm - 10.5pt,numbering:none)
  counter(page).update(1);[#metadata(none)<yzu-main>];counter(heading).update(0)
  set heading(numbering:hn)
  show heading:it=>{
    let k=it.level
    let n=(16pt,15pt,14pt,12pt).at(calc.min(k,4)-1)
    let gap=(44pt,33pt,22pt,0pt).at(calc.min(k,4)-1)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    set text(overhang:false)
    block(width:100%,sticky:true,inset:(top:gap),below:gap,
      align(if k==1 or (human and k==2){center}else{left},
        text([#prefix(it)#it.body],font:s,size:n,weight:"bold")))
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let es=math.equation.where(block:true)
  let bucket(l)={
    let ap=query(<yzu-app>).filter(x=>x.location().page()<=l.page()).len()
    if ap>0{(ap:true,n:ap)}
    else{
      let h=query(heading).filter(x=>x.level==1 and x.numbering!=none and x.location().page()<=l.page()).at(-1,default:none)
      (ap:false,n:if h==none{1}else{counter(heading).at(h.location()).first()})
    }
  }
  let fmt(sel,n,sep:"-")=context{
    let qs=query(sel).filter(x=>x.numbering!=none).slice(0,n)
    let k=qs.at(-1,default:none)
    if k==none{[1#sep#n]}else{
      let j=bucket(k.location())
      [#if j.ap{[附]}#j.n#sep#qs.filter(x=>bucket(x.location())==j).len()]
    }
  }
  show fs:set figure(supplement:[图],numbering:n=>fmt(fs,n))
  show ts:set figure(supplement:[表],numbering:n=>fmt(ts,n))
  show es:set math.equation(supplement:[式],numbering:n=>[(#fmt(es,n,sep:"."))],number-align:right)
  set figure.caption(separator:h(.55em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:s,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  show fs:f=>{
    set block(breakable:false)
    f
  }
  show ts:set figure.caption(position:top)
  set table(align:center+horizon,stroke:none,inset:(x:3pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show ts:f=>{
    show table:x=>{
      let h=x.children.at(0,default:none)
      if h!=none and h.func()==table.header and not x.children.any(q=>q.func()==table.hline){
        let n=x.columns.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #fmt(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt))
        })
        table(columns:x.columns,table.header(r,table.hline(stroke:1pt),..h.children,table.hline(stroke:.55pt)),..x.children.slice(1),table.hline(stroke:1pt))
      }else{x}
    }
    block(breakable:true,above:8pt,below:8pt,f)
  }
  set footnote(numbering:n=>fmt(footnote,n,sep:"."))
  show footnote.entry:set text(font:s,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  let h=0
  for x in chapters{
    if root(x){
      if h>0{br()};h+=1
      let t=x.body
      if t==[前言] or t==[结语]{
        let mark=heading(t,numbering:none,outlined:true)
        let tag=x.at("label",default:none)
        if tag==none{mark}else{[#mark#tag]}
      }else{x}
    }else{x}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    br();sec([参考文献]);render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:10pt)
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
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  if has("appendix"){pagebreak(weak:true);render-appendix(slots.appendix)}
  if not b and has("publications"){br();sec([攻读学位期间取得的研究成果]);slots.publications}
  if not b and has("acknowledgements"){br();sec([致谢]);slots.acknowledgements}
}
