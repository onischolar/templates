
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let school=if blind{"****************"}else{"西北农林科技大学"}
  let work=if g("design_report")==true{"毕业设计"}else{"毕业论文"}
  let print-layout=g("print_layout")==true
  let face=latin-serif+zh-serif;let bold=zh-strong
  let geo=(paper:"a4",margin:(x:26mm,top:30mm,bottom:25mm))
  let leaf(c)=page(..geo,header:none,footer:none,numbering:none,c)
  let next()=pagebreak(weak:true)
  let recto()={
    [#metadata(none)<nwafu-ug-before-recto>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<nwafu-ug-after-recto>]
  }
  let blank(physical)=query(<nwafu-ug-before-recto>).zip(query(<nwafu-ug-after-recto>)).any(((a,b))=>
    a.location().page() < physical and physical < b.location().page())
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(c)=c.func()==heading and c.depth==1
  let t(c,n:12pt,f:face,w:"regular")=text(c,size:n,font:f,weight:w,top-edge:1em,bottom-edge:0pt)
  let centered(c,n:16pt,f:bold,w:"bold",lead:4pt)=block(width:100%,{
    set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    align(center,t(c,n:n,f:f,w:w))
  })
  let field(k,v)=(t(k,n:16pt),block(width:100%,centered(v,n:16pt,f:face,w:"regular")))
  let form(fields)=align(center,block(width:138mm,grid(columns:(41mm,1fr),column-gutter:3mm,row-gutter:10pt,align:left+horizon,..fields.flatten())))
  let banner(cn,en) = {
    if blind{centered(school,n:18pt,f:face,w:"regular")}
    else{align(center,grid(columns:(auto,auto),column-gutter:4mm,align:center+horizon,image("assets/seal.png",width:21mm),image("assets/wordmark.png",width:83mm)))}
    v(13mm);centered([#if g("cohort")!=""{[#g("cohort") 届 ]}本 科 #work],n:22pt)
    v(13mm);centered(cn,n:22pt,lead:4pt)
    if en!=[] {v(12pt);centered(en,n:22pt,f:latin-serif,w:"regular",lead:4pt)}
  }
  let cn=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]}
  let en=if g("title_en")==""{[]}else if g("subtitle_en")==""{g("title_en")}else{[#g("title_en"): #g("subtitle_en")]}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if g("spine_only")==true and not blind {
    let col(v)=stack(dir:ttb,..v.map(q=>box(height:12pt,width:11pt,align(center,t(q,n:10.5pt)))))
    let cols(v,n)={
      let a=v.clusters().chunks(n).rev()
      if a.len()>0{grid(columns:(auto,)*a.len(),column-gutter:3pt,..a.map(col))}
    }
    return leaf(align(center,stack(dir:ttb,spacing:9mm,
      cols(meta.title,29),cols(names.join("、"),14),col(school.clusters()))))
  }
  if g("outer_cover")==true {
    leaf({
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      v(13mm);banner(cn,en);v(1fr)
      if not blind {
        form((field([作　　　者：],names.join("、")),field([指 导 教 师：],p("advisor")),
          ..if p("coadvisor")!=""{(field([合作指导教师：],p("coadvisor")),)}else{()}))
      }
      v(.7fr);centered(g("date"),n:14pt,f:face);v(9mm)
    })
  }
  leaf({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    if not blind {align(right,[学号：#p("student_id")])}
    v(12mm);banner(cn,en);v(1fr)
    form((..if blind{()}else{(field([学 生 姓 名：],names.join("、")),field([指 导 教 师：],p("advisor")),
      ..if p("coadvisor")!=""{(field([合作指导教师：],p("coadvisor")),)}else{()})},
      field([申请学位类别：],g("degree")),field([专 业 名 称：],g("major")),..if blind{()}else{(field([培 养 单 位：],p("college")),)}))
    v(15mm);centered(g("date"),n:14pt,f:face);v(9mm)
  })
  if not blind and p("fund_name")!=""{leaf(align(horizon,{
    centered([项目资助]);v(20pt);par([本研究得到#p("fund_name")#if p("fund_number")!=""{[（编号：#p("fund_number")）]}资助。]);v(1fr)
  }))}
  let sign(k)=align(left,[#k 签名：　　　　　　　　　时间：　　　年　　　月　　　日])
  if p("declaration_pdf")!=""{oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,))}
  else{leaf({
    set par(leading:8pt,spacing:8pt)
    centered([本科生毕业论文的原创性声明]);v(15pt)
    par([本人声明：所呈交的毕业论文是我个人在导师指导下独立进行的研究工作及取得的研究结果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究结果，也不包含其他人和自己本人已获得#school 或其它教育机构的学位或证书而使用过的材料。与我一同工作的同事对本研究所做的任何贡献均已在论文的致谢中作了明确的说明并表示了谢意。如违反此声明，一切后果与法律责任均由本人承担。])
    v(12pt);sign([本 科 生]);v(23pt)
    centered([本科生毕业论文的使用授权说明]);v(15pt)
    par([本毕业论文的知识产权归属#school。本人同意#school 保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文被查阅和借阅。])
    par([本人保证，在毕业离开#school 后，发表或者使用本毕业论文及其相关的工作成果时，将以#school 为第一署名单位，如有违反，愿意按《中华人民共和国著作权法》等有关规定接受处理并承担法律责任。])
    par([任何收存和保管本论文各种版本的其他单位和个人（包括作者本人）未经本论文作者的导师同意，不得有对本论文进行复制、修改、发行、出租、改编等侵犯著作权的行为，否则，按违背《中华人民共和国著作权法》等有关规定处理并追究法律责任。])
    v(10pt);sign([本 科 生]);v(7pt);sign([指导教师])
  })}
  let hno(..rest)={let ns=rest.pos();if ns.len()==1{[第#numbering("一",ns.first())章]}else{numbering("1.1",..ns)}}
  set heading(numbering:hno)
  show heading: hd=>context {
    let n=(16pt,15pt,14pt,12pt).at(hd.level - 1,default:12pt)
    let above=(40pt,20pt,10pt,0pt).at(hd.level - 1,default:0pt)
    let below=(20pt,10pt,0pt,0pt).at(hd.level - 1,default:0pt)
    let prefix=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    block(width:100%,sticky:true,above:above,below:below,{
      set par(leading:20pt - n,spacing:20pt - n,first-line-indent:0pt,justify:false)
      align(if hd.level==1{center}else{left},t(prefix+hd.body,n:n,f:bold,w:"bold"))
    })
  }
  let latest(physical) = query(<nwafu-ug-special>).filter(m=>m.location().page()<=physical).last(default:none)
  let running = context {
    let physical=here().page()
    counter(footnote).update(0)
    if not blank(physical) {
      let phase=query(<nwafu-ug-body>).first(default:none)
      let body-page=phase!=none and phase.location().page()<=physical
      let hd=query(heading.where(level:1)).filter(z=>z.location().page()<=physical).last(default:none)
      let special=latest(physical)
      let caption=if body-page and calc.even(physical - phase.location().page() + 1){[#school 本科#work]}
        else if body-page and hd!=none and hd.location().page()>=phase.location().page(){
          if hd.numbering==none{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)#hd.body]}
        }else if special!=none {special.value}else{[]}
      set par(first-line-indent:0pt,spacing:0pt,leading:0pt)
      centered(caption,n:10.5pt,f:face,w:"regular");v(2pt);line(length:100%,stroke:1pt)
    }
  }
  let fol(s)=context if not blank(here().page()){align(center,t(counter(page).display(s),n:10.5pt,f:latin-serif))}
  let simple(c,en:false)={v(40pt);centered(c,f:if en{latin-serif}else{bold});v(20pt)}
  let front-heading(c,en:false) = {
    [#metadata(c)<nwafu-ug-special>]
    place(top+left,{show heading: hide;heading(c,numbering:none)})
    simple(c,en:en)
  }
  set page(..geo,header:running,header-ascent:10mm,footer:fol("I"),numbering:"I",footer-descent:7.5mm)
  counter(page).update(1)
  if "abstract" in slots {
    front-heading([摘要]);slots.abstract
    if meta.keywords_list.len()>0{
      v(20pt);block({set par(first-line-indent:0pt);t([#strong([关键词：])#meta.keywords_list.join("; ")],n:10.5pt)})
    }
  }
  if "abstract-en" in slots {
    next();set text(font:latin-serif,lang:"en")
    front-heading([ABSTRACT],en:true);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(20pt);block({set par(first-line-indent:0pt);t([#strong([KEY WORDS: ])#meta.keywords_en_list.join("; ")],n:10.5pt,f:latin-serif)})
    }
  }
  if kids(slots.body).any(chapter) {
    recto();[#metadata([目次])<nwafu-ug-special>];simple([目次])
    show outline.entry: e=>link(e.element.location(),block(above:if e.level==1{6pt}else{0pt},below:0pt,{
      set text(font:if e.level==1{bold}else{face},size:12pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      pad(left:(e.level - 1)*1em,[#e.prefix()#h(.3em)#e.body()#h(.3em)#box(width:1fr,repeat[·])#h(.3em)#e.page()])
    }))
    outline(title:none,depth:3)
  }
  if g("list_figures")==true{next();front-heading([插图清单]);outline(title:none,target:figure.where(kind:image))}
  if g("list_tables")==true{next();front-heading([附表清单]);outline(title:none,target:figure.where(kind:table))}
  if "symbols" in slots {next();front-heading([主要符号注释表]);pad(left:1em,slots.symbols)}
  if "glossary" in slots {next();front-heading([术语表]);pad(left:1em,slots.glossary)}
  if print-layout{recto()}else{next()}
  set page(..geo,header:running,header-ascent:10mm,footer:fol("1"),numbering:"1",footer-descent:7.5mm)
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<nwafu-ug-body>]
  let fc=figure.where(kind:image);let tc=figure.where(kind:table);let eq=math.equation.where(block:true)
  let ch=counter("nwafu-ug-chapter");let app=counter("nwafu-ug-appendix")
  let fn(n)=if app.get().first()>0{numbering("A.1",app.get().first(),n)}else{numbering("1-1",calc.max(1,ch.get().first()),n)}
  let en(n)=if app.get().first()>0{numbering("A-1",app.get().first(),n)}else{fn(n)}
  let zero()={for q in (fc,tc,eq){counter(q).update(0)}}
  let caption-en(f) = context {
    let at=query(tc).position(x=>x.location()==f.location())
    let label=g("captions_tables_en").split("\n").at(at,default:"")
    if label!="" and f.caption!=none {
      if f.numbering!=none{centered([Table #numbering(f.numbering,..counter(tc).at(f.location()))#h(.55em)#label],n:10.5pt,f:latin-serif,w:"regular")}
      else{centered(label,n:10.5pt,f:latin-serif,w:"regular")}
    }
  }
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  show figure.caption:set block(above:10pt)
  show fc:set figure(supplement:[图],numbering:fn)
  show tc:set figure(supplement:[表],numbering:fn)
  show tc:set figure.caption(position:top)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  show tc: f => {
    show figure.caption: x=>{x;caption-en(f)}
    show table: t => {
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(q=>q.func()==table.hline){
        let cols=hdr.children.len()
        let cont=table.cell(colspan:cols,inset:0pt,context if here().page()>f.location().page(){
          block(above:0pt,below:0pt,inset:(bottom:6pt),centered([表 #numbering(f.numbering,..counter(tc).at(f.location()))（续）],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:(1fr,)*cols,align:t.align,inset:t.inset,stroke:none,
          table.header(cont,table.hline(stroke:1.5pt),..hdr.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  show eq:set math.equation(numbering:n=>[（#en(n)）],number-align:right)
  set footnote(numbering:n=>if n<=20{str.from-unicode(9311+n)}else{str(n)})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  let started=false
  for x in kids(slots.body) {
    if chapter(x){if started{if print-layout{recto()}else{next()}};v(40pt);started=true;ch.step();zero()}
    x
  }
  let part(h,c)={next();v(40pt);heading(h,numbering:none);c}
  let bib=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    let group= ("zh","ja","en")
    let entries=group.map(k=>bib.filter(r=>r.lang==k)).flatten()+bib.filter(r=>not group.contains(r.lang))
    part([参考文献],{
      set text(size:10.5pt)
      {set par(first-line-indent:0pt,hanging-indent:2em,leading:5.5pt,spacing:8.5pt);slots.at("bib_manual", default: none)}
      if entries.len()>0{oni-bib-default(mode:"hanging",entries:entries,leading:5.5pt,entry-spacing:8.5pt,hanging-indent:2em)}
    })
  }
  if "appendix" in slots{
    let xs=kids(slots.appendix)
    if not xs.any(chapter){app.update(1);zero();part([附录A],xs.join())}
    else {
      let i=0
      let first=xs.position(chapter)
      for (idx,x) in xs.enumerate(){
        if idx < first{continue}
        if chapter(x){
          i+=1;next();v(40pt);app.update(i);zero();counter(heading).update((i,0))
          let prefix=if idx==first{xs.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录#numbering("A",i)#h(1em)#text(size:0pt)[ ]#x.body],numbering:none)
          let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}
          prefix.join()
        }
        else if x.func()==heading{heading(x.body,level:x.depth,numbering:"A.1")}
        else{x}
      }
    }
  }
  if not blind and "acknowledgements" in slots{part([致谢],slots.acknowledgements)}
  if not blind and ("biography" in slots or "publications" in slots){
    part([作者简历],{slots.at("biography",default:[]);slots.at("publications",default:[])})
  }
}
