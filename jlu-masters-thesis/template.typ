#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let g(k,default:"")=meta.at(k,default:default)
  let has(k)=slots.at(k,default:[])!=[]
  let who=if blind{()}else{meta.authors}
  let cn=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=zh-kai
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let p(c,size:12pt,font:cn,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    c
  }))
  let columns(items,indent:0pt,width:130mm,field-font:cn)=align(center,block(width:width,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    grid(columns:(32mm,1fr),row-gutter:9pt,column-gutter:4pt,..items.map(((k,v))=>(text(k,font:sans,weight:"bold"),block(width:100%,inset:(left:indent,bottom:3pt),stroke:(bottom:.4pt),text(v,font:field-font)))).flatten())
  }))
  let name=who.map(a=>a.name).join("、")
  set document(title:meta.title,author:who.map(a=>a.name))
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let margins=(top:25mm,left:25mm,bottom:20mm,right:20mm)
  let professional=g("professional",default:false)==true
  let duplex=g("duplex",default:false)==true
  let sec=g("security",default:"公开")
  let folio(fmt)=context{
    let n=counter(page).get().first()
    p(counter(page).display(fmt),size:9pt,font:latin-serif,place:if duplex and calc.even(n){left}else{right})
  }
  let formal-sheet(body)=page(paper:"a4",margin:margins,header:none,footer:none,body)
  let fields(pairs)={
    set text(font:cn,size:14pt)
    align(center,block(width:118mm,grid(columns:(32mm,1fr),align:left,column-gutter:2mm,row-gutter:10pt,..pairs.flatten())))
  }
  if not blind{formal-sheet({
    set text(size:12pt,weight:"bold")
    grid(columns:(1fr,1fr),align:(left,right),row-gutter:4pt,
      [分类号：#g("classification")],[单位代码：10183],[研究生学号：#g("student_id")],[密级：#sec])
    v(21pt)
    align(center,image("assets/jlu-emblem.jpeg",width:30mm))
    p([吉林大学],font:cn,size:25pt,weight:"bold",place:center,above:7pt,below:9pt)
    p([硕士学位论文],font:cn,size:30pt,weight:"bold",place:center,below:7pt)
    p(if professional{[（专业学位）]}else{[（学术学位）]},size:16pt,place:center,below:23pt)
    p(meta.title,font:sans,size:16pt,weight:"bold",place:center,below:11pt)
    if g("title_en")!=""{p(g("title_en"),font:latin-sans,size:15pt,place:center,below:17pt)}
    v(1fr)
    fields((([作者姓名：],name),(if professional{[类　　别：]}else{[专　　业：]},g(if professional{"degree"}else{"major"})),(if professional{[领域（方向）：]}else{[研究方向：]},g("direction")),([指导教师：],g("adviser")),([培养单位：],g("school"))))
    p(g("submitted"),size:14pt,place:center,above:20pt,below:12pt)
  })}
  formal-sheet({
    v(if blind{115pt}else{61pt})
    block(width:100%,stroke:(top:.65pt,bottom:.65pt),inset:(y:13pt),p(meta.title,font:cn,size:16pt,place:center))
    if g("title_en")!=""{p(g("title_en"),font:latin-sans,size:16pt,place:center,above:18pt)}
    if not blind{
      v(48pt)
      fields((([作者姓名：],name),(if professional{[领域（方向）：]}else{[专业名称：]},g(if professional{"direction"}else{"major"})),([指导教师：],g("adviser")),(if professional{[类　　别：]}else{[学位类别：]},g("degree")),([答辩日期：],g("defended"))))
    }
  })
  let signed(k,title,body)=if g(k)!="" {formal-sheet(align(center,image("/"+g(k),page:1,width:100%)))}else{formal-sheet({
    v(22pt)
    p(title,size:16pt,place:center,below:23pt)
    set text(size:14pt)
    set par(leading:8pt,spacing:8pt,first-line-indent:(amount:28pt,all:true),justify:true)
    body
  })}
  if not blind{
    signed("original_scan",[吉林大学硕士学位论文原创性声明],{
      [本人郑重声明：所呈交学位论文，是本人在指导教师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      p([学位论文作者签名：　　　　　　　　　],size:14pt,above:43pt)
      p([日期：　　　年　　月　　日],size:14pt,above:19pt)
    })
    signed("authorized_scan",[关于学位论文使用授权的声明],{
      [本人完全了解吉林大学有关保留、使用学位论文的规定，同意吉林大学保留或向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅；本人授权吉林大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存论文和汇编本学位论文。]
      p([（保密论文在解密后应遵守此规定）],size:14pt,above:8pt)
      p([论文级别：☑︎ 硕士　　□ 博士],size:14pt,above:24pt)
      p([学科专业：#g("major",default:g("direction"))],size:14pt,above:8pt)
      p([论文题目：#meta.title],size:14pt,above:8pt)
      p([作者签名：　　　　　　　　指导教师签名：],size:14pt,above:30pt)
      p([日期：　　　年　　月　　日],size:14pt,above:24pt)
    })
  }
  let label-head(c,len:16pt,font:sans,listed:true)={
    show heading:it=>p(it.body,size:len,font:font,weight:"bold",place:center,below:6pt,keep:true)
    heading(c,numbering:none,outlined:listed)
  }
  let keywords(tag,items,font:cn,size:12pt,sep:"　")=if items.len()>0{p([#strong(tag)#h(.4em)#items.join(sep)],size:size,font:font,above:8pt)}
  let front-folio=context{
    let last=query(<jlu-front-end>).first(default:none)
    if last==none or here().page() <= last.location().page(){folio("I")}
  }
  set page(paper:"a4",margin:margins,header:none,footer:front-folio,numbering:"I")
  counter(page).update(1)
  if not blind and has("foreword"){label-head([前言]);slots.foreword;pagebreak(weak:true)}
  let named-sizes=(16pt,15pt,14pt,12pt)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[第 #n.first() 章]}else{numbering("1.1",..n)}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading:it=>{
    let n=it.level
    set text(font:if n==1{sans}else{sans},size:named-sizes.at(calc.min(4,n)-1),weight:"bold")
    set align(if n==1{center}else{left})
    it
  }
  if has("abstract"){
    set text(font:cn,size:12pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true))
    label-head([摘　要],len:15pt,listed:false)
    slots.abstract
    keywords([关键词：],meta.keywords_list,size:12pt,sep:"，")
    pagebreak(weak:true)
  }
  if has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(font:latin-serif,size:12pt,lang:"en")
    set par(leading:2pt,spacing:2pt,first-line-indent:(amount:24pt,all:true))
    if false and g("title_en")!=""{p(g("title_en"),size:16pt,weight:"bold",font:latin-serif,place:center,below:8pt,keep:true)}
    label-head([Abstract],len:15pt,font:latin-serif,listed:false)
    slots.at("abstract-en",default:[])
    keywords([Key words:],meta.keywords_en_list,font:latin-serif,size:12pt,sep:", ")
    pagebreak(weak:true)
  }
  
  let body-nodes=if slots.body.has("children"){slots.body.children}else{(slots.body,)}
  let entries=body-nodes.any(x=>x.func()==heading and x.at("outlined",default:true)) or has("conclusions") or has("notes") or has("appendix") or (slots.at("bibliography",default:none) not in (none,[],[ ])) or (not blind and (has("foreword") or has("biography") or has("publications") or has("acknowledgements")))
  if entries{
  label-head([目　录],len:16pt,listed:false)
  show outline.entry:it=>{
    let n=it.level
    let s=14pt
    let v=it.element
    let prefix=it.prefix()
    let b=[#text(it.body(),size:s,font:cn,weight:"regular")#h(.4em)#box(width:1fr,it.fill)#h(.4em)#it.page()]
    block(width:100%,above:0pt,below:3pt,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);link(v.location(),it.indented(prefix,b))})
  }
  outline(title:none,depth:4,indent:14pt)
  }
  if g("lists_of_figures_tables",default:false)==true{
    pagebreak(weak:true)
    label-head([插图清单],listed:false)
    outline(title:none,target:figure.where(kind:image))
    label-head([附表清单],listed:false)
    outline(title:none,target:figure.where(kind:table))
  }
  [#metadata(none)<jlu-front-end>]
  pagebreak(weak:true,to:if duplex{"odd"}else{none})
  let running=context{
    let page-number=counter(page).get().first()
    let seen=query(<jlu-running>).filter(x=>x.location().page() <= here().page())
    let line=if duplex and calc.even(page-number){[吉林大学硕士学位论文]}else if seen.len()>0{seen.last().value}else{[]}
    if line!=[]{block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),p(line,size:9pt,font:kai,place:center))}
  }
  set page(paper:"a4",margin:margins,header:running,header-ascent:3mm,footer:folio("1"),numbering:"1")
  counter(page).update(1)

  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:sans,size:12pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:set text(font:cn,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show figure.where(kind:table): fig=>{
    show table:t=>{
      let first=t.children.first(default:none)
      if first!=none and first.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let total=t.columns.len()
        let continued=context if here().page()>fig.location().page(){
          block(above:0pt,below:0pt,inset:(bottom:6pt),align(left,text([续表],font:sans,size:10.5pt)))
        }
        block(breakable:true,table(columns:t.columns,align:t.align,table.header(
          table.cell(colspan:total,inset:0pt,continued),table.hline(stroke:.85pt),..first.children,table.hline(stroke:.45pt)
        ),..t.children.slice(1),table.hline(stroke:.85pt)))
      }else{t}
    }
    fig
  }
  show math.equation.where(block:true):eq=>context{
    if eq.numbering==none{eq}else{
      let number=numbering(eq.numbering,..counter(math.equation).at(eq.location()))
      let formula=math.equation(eq.body,block:true,numbering:none)
      layout(area=>{
        let w=measure(math.equation(eq.body,block:false)).width
        let no=measure(number).width
        if (area.width - w)/2 < no+9pt{eq}else{
          grid(columns:(1fr,auto,1fr),align:(left+horizon,center+horizon,right+horizon),[],formula,[#box(width:1fr,repeat([·],gap:.18em))#h(.3em)#number])
        }
      })
    }
  }
  let fold(c,appendix:false)={
    let parts=if c.has("children"){c.children}else{(c,)}
    let top(x)=x.func()==heading and x.depth==1 and x.at("outlined",default:true)
    let cnseq(n)=numbering("一",n)
    let render(list,id)={
      let n(v)=if appendix{numbering("A-1",id,v)}else if true{numbering("1.1",id,v)}else{numbering("1",v)}
      if appendix and false{
        show figure.where(kind:image):set figure(numbering:n)
        show figure.where(kind:table):set figure(numbering:n)
        set math.equation(numbering:v=>[（#cnseq(v)）],number-align:right,supplement:[式])
        list.join()
      }else{
        show figure.where(kind:image):set figure(numbering:n)
        show figure.where(kind:table):set figure(numbering:n)
        set math.equation(numbering:v=>[#"（"#n(v)#"）"],number-align:right,supplement:[式])
        list.join()
      }
    }
    let left=()
    let ch=0
    let first=if appendix{parts.position(top)}else{none}
    for (idx,v) in parts.enumerate(){
      if first!=none and idx < first{continue}
      if top(v) and appendix{
        render(left,calc.max(ch,1));left=();ch+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        let prefix=if idx==first{parts.slice(0,idx)}else{()}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        let h=heading([附录 #numbering("A",ch)　#v.body],level:2,numbering:none)
        let tag=v.at("label",default:none);if tag==none{h}else{[#h#tag]}
        left+=prefix
      }else if top(v) and not appendix{
        render(left,calc.max(ch,1));left=()
        ch+=1
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        [#metadata([第 #ch 章　#v.body])<jlu-running>]
        v
      }else{left.push(v)}
    }
    render(left,calc.max(ch,1))
  }
  fold(slots.body)
  if has("conclusions"){pagebreak(weak:true);[#metadata([结论])<jlu-running>];label-head([结论]);fold(slots.conclusions)}
  if has("notes"){label-head([注释]);slots.notes}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    pagebreak(weak:true)
    [#metadata([参考文献])<jlu-running>]
    label-head([参考文献],len:16pt)
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    [#metadata([附录])<jlu-running>]
    label-head([附录])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    fold(slots.appendix,appendix:true)
  }
  if not blind and (has("biography") or has("publications")){
    pagebreak(weak:true)
    set page(header:none)
    label-head([作者简介及科研成果])
    slots.at("biography",default:[])
    slots.at("publications",default:[])
  }
  if blind and has("publications-blind"){pagebreak(weak:true);set page(header:none);label-head([科研成果]);slots.at("publications-blind")}
  if not blind and has("acknowledgements"){pagebreak(weak:true);set page(header:none);label-head([致谢]);slots.acknowledgements}
}
