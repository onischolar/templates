#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let b=meta.is_blind; let p(k)=if b{""}else{g(k)}
  let doctoral=g("doctoral",d:false)==true
  let professional=not doctoral and g("professional",d:false)==true
  let kind=if doctoral{"博士"}else{"硕士"}
  let school="中国计量大学"
  let label=kind+"学位论文"
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let separated(items,delim)={let keep=items.filter(x=>x!="");if keep.len()==0{""}else{keep.join(delim)}}
  let sup=separated(((p("supervisor"),p("supervisor_rank")),(p("supervisor2"),p("supervisor2_rank")))
    .map(a=>separated(a," ")),"；")
  let name-label=[作者姓名];let advisor-label=[指导教师]
  let primary=if professional{[专业类别]}else{[一级学科]}
  let secondary=if professional{[专业领域]}else{[二级学科]}
  let face=latin-serif+zh-serif; let strong=latin-sans+zh-sans
  let geo=(paper:"a4",margin:30mm)
  let next()=pagebreak(weak:true)
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let bare(c)=page(..geo,header:none,footer:none,numbering:none,c)
  let ctext(c,n:16pt,f:face,w:"regular",pitch:20pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:calc.max(0pt,pitch - n),spacing:calc.max(0pt,pitch - n))
    align(center,text(font:f,size:n,weight:w,c))
  })
  let form(rows)=align(center,block(width:110mm,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set text(font:face,size:16pt)
    let cells=rows.map(((k,v))=>(box(width:0pt,height:1.2cm),k,block(inset:(y:4pt),align(center,v)))).flatten()
    grid(columns:(0pt,44mm,1fr),align:center+horizon,..cells)
  }))
  let titles(gap:36pt)={
    ctext(label,n:26pt,pitch:36pt,w:"bold");v(gap)
    ctext(underline(meta.title),n:22pt,pitch:36pt)
    if g("title_en")!=""{v(14pt);ctext(underline(g("title_en")),n:22pt,f:latin-serif,pitch:36pt)}
  }
  let wordmark()=align(center,image("wordmark.jpeg",width:75.8mm))
  let cover-fields=((name-label,names.join("、")),(advisor-label,sup),(primary,g("major")),(secondary,g("major2")))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  bare({
    wordmark();v(40pt);titles()
    v(1fr);form(cover-fields);v(0.8fr)
    if p("submit_date")!=""{ctext(p("submit_date"),n:15pt)}
    v(60pt)
  })
  if g("title_en")!=""{bare({
    let en(c,n:22pt)=ctext(c,n:n,f:latin-serif,pitch:36pt)
    v(7pt);en(g("title_en"));v(34pt)
    if not b{
      en([By]);v(14pt);en(if p("name_en")!=""{p("name_en")}else{names.join(", ")});v(54pt)
    }else{v(125pt)}
    en([A Dissertation Submitted to]);v(14pt)
    en([China Jiliang University]);v(14pt)
    en([In Partial Fulfillment of The Requirement]);v(14pt)
    en([For The Degree of]);v(14pt)
    en([#(if doctoral{"Doctor"}else{"Master"})#if g("degree_en")!=""{[ of #g("degree_en")]}])
    v(1fr);if p("submit_date_en")!=""{en(p("submit_date_en"),n:15pt)};v(60pt)
  })}
  if not b{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{bare({
      ctext([独创性声明],n:18pt,w:"bold");v(20pt)
      par([本人声明所呈交的学位论文是本人在导师指导下进行的研究工作和取得的研究成果，除了文中特别加以标注和致谢之处外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得 中国计量大学 或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。])
      v(54pt);grid(columns:(1.1fr,1fr),[学位论文作者签名：],[签字日期：　年　月　日])
      v(1fr);ctext([学位论文版权使用授权书],n:18pt,w:"bold");v(20pt)
      par([本学位论文作者完全了解 中国计量大学 有关保留、使用学位论文的规定。特授权 中国计量大学 可以将学位论文的全部或部分内容编入有关数据库进行检索，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅和借阅。同意学校向国家有关部门或机构送交论文的复印件和磁盘。（保密的学位论文在解密后适用本授权说明。）])
      v(17pt);grid(columns:(1fr,1fr),row-gutter:38pt,[学位论文作者签名：],[导师签名：],
        [签字日期：　年　月　日],[签字日期：　年　月　日]);v(64pt)
    })}
  }
  bare({
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    let pair(k,v)=[#k#h(1em)#underline(v)]
    let sec=if g("secrecy")==""{"公开"}else{g("secrecy")}
    grid(columns:(1fr,auto),align:(left,right),row-gutter:10pt,pair([中图分类号],g("classification")),pair([学校代码],[10356]),
      pair([UDC],g("udc")),pair([密级],sec))
    let compact=meta.title.clusters().len()>32 or g("title_en").clusters().len()>50 or names.len()>2 or sup.clusters().len()>20
    v(16pt);wordmark();v(if compact{24pt}else{53pt});titles(gap:if compact{24pt}else{36pt})
    v(1fr);form(cover-fields+(([研究方向],g("direction")),([培养学院],p("college")),([申请学位],g("degree_cn"))));v(if compact{20pt}else{28pt})
  })

  set heading(numbering:(..v)=>{
    let i=v.pos();if i.len()==1{[第 #i.first() 章]}else{numbering("1.1",..i)}
  })
  show heading:hd=>{
    let i=calc.min(hd.level - 1,3)
    let fs=(16pt,14pt,13pt,12pt).at(i);let before=(24pt,24pt,12pt,12pt).at(i)
    let c=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(if i==0{2em}else{1em})#hd.body]}
    set text(font:strong,size:fs,weight:"bold")
    set par(first-line-indent:0pt,leading:20pt - fs,spacing:20pt - fs,justify:false)
    block(width:100%,sticky:true,above:before,below:if i==0{18pt}else{6pt},align(if i==0{center}else{left},c))
  }
  let mark(t,listed:true)=place(top+left,{show heading: hide; heading(t,numbering:none,outlined:listed)})
  let running=context{
    counter(footnote).update(0)
    let i=here().page();let hd=query(heading.where(level:1)).filter(x=>x.location().page()<=i).last(default:none)
    let cap=if hd==none{[]}else if hd.numbering==none{hd.body}
      else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(2em)#hd.body]}
    block(width:100%,height:24pt,spacing:0pt,{
      set text(font:face,size:10.5pt);set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
      place(top+left,dy:1.2pt,block(width:100%,grid(columns:(1fr,1.25fr),align:(left,right),school+label,cap)))
      place(bottom+left,dy:-7.8pt,line(length:100%,stroke:.5pt))
    })
  }
  let fol(n)=context align(center,move(dy:-2pt,text(font:latin-serif,size:10.5pt,counter(page).display(n))))
  set page(..geo,header:running,header-ascent:0pt,footer:fol("I"),footer-descent:8pt,numbering:"I")
  counter(page).update(1)
  let tops(t,en:false)={v(29pt);ctext(t,n:16pt,w:"bold",f:if en{latin-sans}else{strong});v(18pt)}
  let summary(c,en:false)={
    mark(if en{[Abstract]}else{[摘要]})
    tops(if en{[Abstract]}else{[摘　要]},en:en)
    {set text(font:if en{latin-serif}else{face});c}
    let keywords=if en{meta.keywords_en_list}else{meta.keywords_list}
    let kw=if en{[Keywords: ]}else{[关键词：]}
    let cl=if en{[Classification: ]}else{[分类号：]}
    let code=separated((g("classification"),g("udc")),if en{"; "}else{"；"})
    let bit(t,s)=block({set par(first-line-indent:0pt);[#text(t,font:if en{latin-serif}else{strong},weight:"bold")#s]})
    if keywords.len()>0{v(12pt);bit(kw,keywords.join(if en{"; "}else{"；"}))}
    if code!=""{v(12pt);bit(cl,code)}
  }
  if "abstract" in slots{summary(slots.abstract)}
  if "abstract-en" in slots{next();summary(slots.at("abstract-en"),en:true)}
  let items=parts(slots.body)
  let idx(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((j,_))=>j)
  let bx=idx(items)
  if bx.len()>0{
    next();mark([目　录],listed:false);tops([目　录])
    show outline.entry:it=>link(it.element.location(),{
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      it.indented(if it.prefix()==none{none}else{[#it.prefix()#h(.65em)]},[
        #it.body()#h(.3em)#box(width:1fr,repeat[.])#h(.3em)#it.page()
      ])
    })
    outline(title:none,depth:3,indent:2em)
  }
  if g("lists",d:false)==true{
    context if query(figure.where(kind:image).or(figure.where(kind:table))).len()>0{
      next();mark([图和附表清单]);tops([图和附表清单])
      outline(title:none,target:figure.where(kind:image))
      outline(title:none,target:figure.where(kind:table))
    }
  }
  if "symbols" in slots{next();mark([符号和缩略语说明]);tops([符号和缩略语说明]);slots.symbols}
  next()
  set page(..geo,header:running,header-ascent:0pt,footer:fol("1"),footer-descent:8pt,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  let note-no(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote(numbering:note-no)
  set footnote.entry(indent:0pt,gap:2pt)
  show footnote.entry:it=>{
    let loc=it.note.location()
    [#link(loc,note-no(counter(footnote).at(loc).first()))#h(1em)#it.note.body]
  }
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1.5em,leading:2pt,spacing:2pt,justify:false)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:face,size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(below:12pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:2.5pt))
  show table:set text(font:face,size:11pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  let ch=counter("cjlu-chapter");let ap=counter("cjlu-appendix")
  let en-cap(f,key,word)=context if f.numbering!=none{
    let kind=figure.where(kind:f.kind);let j=query(kind).position(y=>y.location()==f.location())
    let add=g(key).split("\n").at(j,default:"")
    if add!=""{ctext([#word #numbering(f.numbering,counter(kind).at(f.location()).first())#h(1em)#add],n:11pt,f:latin-serif,pitch:14pt)}
  }
  show figure.where(kind:image):f=>{
    show figure.caption:c=>[#c#en-cap(f,"figures_en","Fig.")]
    f
  }
  show figure.where(kind:table):f=>{
    show figure.caption:c=>[#c#en-cap(f,"tables_en","Table")]
    show table:t=>{
      let hh=t.children.at(0,default:none)
      if hh!=none and hh.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let k=hh.children.len()
        let repeat=table.cell(colspan:k,inset:0pt,context if here().page()>f.location().page(){
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          v(6pt);align(center,[表 #numbering(f.numbering,n)续#if f.caption!=none{[#h(1em)#f.caption.body]}]);v(5pt,weak:false)
        })
        table(columns:t.columns,rows:t.rows,inset:t.inset,align:t.align,
          table.header(repeat,table.hline(stroke:1.5pt),..hh.children,table.hline(stroke:1pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
  }
  let bodyrun(xs,i,appendix:false)={
    let num(n)=numbering(if appendix{"A.1"}else{"1.1"},i,n)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    set math.equation(numbering:n=>[(#numbering(if appendix{"A-1"}else{"1-1"},i,n))],number-align:right,supplement:[式])
    show math.equation.where(block:true):set block(above:6pt,below:6pt)
    xs.join()
  }
  if bx.len()==0{bodyrun(items,1)}
  else{
    bodyrun(items.slice(0,bx.first()),1)
    for (j,k) in bx.enumerate(){
      if j>0{next()}
      v(24pt);ch.step();reset()
      bodyrun(items.slice(k,bx.at(j + 1,default:items.len())),j + 1)
    }
  }
  let original-heading(x,body,level:none,numbering:none)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-depth=fields.remove("depth",default:none)
    let old-body=fields.remove("body")
    fields.insert("level",if level==none{x.depth}else{level})
    fields.insert("numbering",numbering)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }
  let section(t,c)={next();v(24pt);heading(t,numbering:none);c}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:8.5pt,hanging-indent:2em))
  }
  if "appendix" in slots{
    let ax=parts(slots.appendix);let cuts=idx(ax)
    let sub(x)=if x.func()==heading{{set heading(numbering:"A.1");x}}else{x}
    if cuts.len()==0{reset();section([附录 A],bodyrun(ax.map(sub),1,appendix:true))}
    else{
      for (j,k) in cuts.enumerate(){
        let n=j + 1;reset();counter(heading).update((n,0))
        let prefix=if j==0{ax.slice(0,k)}else{()}
        let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}else{[]}
        next();v(24pt);anchor;original-heading(ax.at(k),[附录 #numbering("A",n)#h(2em)#text(size:0pt)[ ]#ax.at(k).body])
        bodyrun((prefix + ax.slice(k + 1,cuts.at(j + 1,default:ax.len()))).map(sub),n,appendix:true)
      }
    }
  }
  if not b and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if not b and "biography" in slots{section([作者简介],slots.biography)}
}
