#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=if names.len()>0{names.join(", ")}else{""}
  let priv(k)=if blind{""}else{g(k)}
  let margin=(left:30mm,right:25mm,top:25mm,bottom:20mm)
  let new()=pagebreak(weak:true)
  let centered(c,n:12pt,f:latin-serif,w:"regular")={
    set text(font:f,size:n,weight:w,top-edge:.85em,bottom-edge:.15em)
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(center,c)
  }
  let leaf(c)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,c)
  let slot-field(k,v)=if v!="" {[#k #v]}else{[]}
  let rows(fs,d:32mm,w:127mm,gap:7pt)={
    let x=fs.filter(y=>y.last()!="")
    if x.len()>0{align(center,block(width:w,grid(columns:(d,1fr),column-gutter:2mm,row-gutter:gap,align:right+horizon,
      ..x.map(((k,v))=>(box(k),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(left,v)))).flatten())))}
  }
  let advisor=priv("advisor")
  let rank=priv("advisor_rank")
  let named-advisor=if advisor==""{""}else if rank==""{advisor}else{advisor+", "+rank}
  set document(title:meta.title,author:names)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  leaf({
    set text(top-edge:.86em,bottom-edge:.14em)
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    grid(columns:(1fr,1fr),row-gutter:7pt,slot-field([CLC:],g("classification")),align(right,slot-field([Number:],priv("doc_number"))),
      slot-field([UDC:],g("udc")),align(right,if g("available")=="yes"{[Available for reference: Yes]}else if g("available")=="no"{[Available for reference: No]}else{[]}))
    v(.6fr)
    align(center,image("assets/sustech-mark.png",width:155mm,alt:"Southern University of Science and Technology"))
    v(.5fr)
    centered([Undergraduate Thesis],n:36pt,w:"bold")
    v(.5fr)
    set text(size:16pt)
    rows((([Thesis Title:],meta.title),),d:38mm,w:144mm)
    v(.5fr)
    rows((([Student Name:],who),([Student ID:],priv("student_id")),([Department:],priv("department")),
      ([Program:],priv("program")),([Thesis Advisor:],advisor)),d:38mm,w:144mm,gap:11pt)
    v(.7fr)
    if priv("date")!=""{centered([Date: #priv("date")],n:16pt)}
  })
  leaf({
    set text(top-edge:.86em,bottom-edge:.14em)
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    v(1fr)
    centered(meta.title,n:22pt,w:"bold")
    if g("subtitle")!=""{v(12pt);centered(g("subtitle"),n:18pt,w:"bold")}
    if g("title_zh")!=""{v(14pt);centered(g("title_zh"),n:22pt,f:zh-sans)}
    v(1fr)
    set text(size:14pt)
    rows((([Student Name:],who),([Student ID:],priv("student_id")),([Class:],priv("class_group")),
      ([Thesis Advisor:],named-advisor),([Date of Completion:],priv("date"))),d:49mm,w:142mm)
    v(1.25fr)
  })
  if not blind and g("statement_pdf")!=""{
    oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,calc.max(1,calc.floor(g("statement_pages",d:1)))+1))
  }else{
    leaf({
      set text(font:zh-serif,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt)
      v(20pt)
      centered([诚信承诺书],n:18pt,f:zh-sans)
      v(24pt)
      [1. 本人郑重承诺所呈交的毕业设计（论文），是在导师的指导下，独立进行研究工作所取得的成果，所有数据、图片资料均真实可靠。]
      parbreak()
      [2. 除文中已经注明引用的内容外，本论文不包含任何其他人或集体已经发表或撰写过的作品或成果。对本论文的研究作出重要贡献的个人和集体，均已在文中以明确的方式标明。]
      parbreak()
      [3. 本人承诺在毕业论文（设计）选题和研究内容过程中没有抄袭他人研究成果和伪造相关数据等行为。]
      parbreak()
      [4. 在毕业论文（设计）中对侵犯任何方面知识产权的行为，由本人承担相应的法律责任。]
      v(24pt)
      align(right,block([作者签名：　　　　　　　　　\ 年　　　月　　　日]))
    })
  }
  let folio=context centered(counter(page).display("1"),n:10.5pt)
  set page(paper:"a4",margin:margin,header:none,footer:folio,numbering:"1")
  counter(page).update(1)
  set heading(numbering:(..a)=>{
    let v=a.pos()
    if v.len()==1{numbering("1.",v.first())}else{numbering("1.1",..v)}
  })
  show heading:set text(font:latin-serif,weight:"bold",size:12pt,top-edge:12pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(sticky:true,above:11pt,below:7pt)
  show heading.where(level:1):set text(size:16pt,top-edge:16pt)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  let center-heading(c,listed:true)={
    show heading:set align(center)
    heading(c,numbering:none,outlined:listed)
  }
  let named-section(c,b,listed:true)={new();center-heading(c,listed:listed);b}
  let summary(c,tag,body,words,chinese:false)={
    new()
    let font=if chinese{zh-serif}else{latin-serif}
    let label-font=if chinese{zh-sans}else{latin-serif}
    set text(size:14pt,font:font,lang:if chinese{"zh"}else{"en"},top-edge:14pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:if chinese{11pt}else{7pt},spacing:11pt)
    [#text(c,size:16pt,font:label-font,weight:"bold"): #body]
    if words.len()>0{
      v(25pt)
      [#text(tag,size:16pt,font:label-font,weight:"bold"): #words.join(if chinese{"；"}else{"; "})]
    }
  }
  if "abstract" in slots{
    centered(meta.title,n:22pt,w:"bold")
    if g("subtitle")!=""{centered(g("subtitle"),n:18pt,w:"bold")}
    if not blind and who!=""{v(9pt);centered(who,n:14pt);v(7pt)}
    let d=(priv("cohort"),priv("program"),priv("department"),if advisor!=""{"Thesis Advisor: "+advisor}else{""}).filter(x=>x!="")
    if d.len()>0{centered(d.join(" · "),n:12pt);v(7pt)}
    {
      let font=latin-serif
      set text(size:14pt,font:font,top-edge:14pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      [#text("[ABSTRACT]",size:16pt,weight:"bold"): #slots.abstract]
      if meta.keywords_en_list.len()>0{v(25pt);[#text("[Key words]",size:16pt,weight:"bold"): #meta.keywords_en_list.join("; ")]}
    }
  }
  if "abstract-zh" in slots{summary("[摘要]","[关键词]",slots.at("abstract-zh"),meta.keywords_list,chinese:true)}
  let doc=slots.body
  let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
  if xs.any(x=>x.func()==heading) or "abstract" in slots {
    show outline.entry:it=>link(it.element.location(),
      it.indented(it.prefix(),[#text(it.body(),size:14pt,weight:if it.level==1{"bold"}else{"regular"}) #h(.3em)#box(width:1fr,it.fill)#h(.3em)#it.page()]))
    show heading:set text(size:18pt)
    named-section([Contents],outline(title:none,depth:3,indent:0pt),listed:false)
  }
  new()
  counter(heading).update(0)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:4pt)
  show table:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt)
  show figure.where(kind:table):f=>context {
    let bits=if f.body.func()==table{(f.body,)}else if f.body.func()==[].func(){f.body.children}else{(f.body,)}
    let t=bits.first()
    let h=if t.func()==table{t.children.at(0,default:none)}else{none}
    if h!=none and h.func()==table.header and f.caption!=none and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
      let token=("sustech-table-head",f.location())
      let repeat=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,context {
        let first=query(metadata).find(x=>x.value==token)
        if first!=none and here().page()>first.location().page(){
          let n=counter(figure.where(kind:table)).at(f.location()).at(0,default:1)
          block(width:100%,inset:(bottom:5pt),align(right,text([Continued Table #numbering(f.numbering,n)],size:10.5pt)))
        }
      })
      block(width:100%,breakable:true,{
        block(sticky:true,below:f.gap,{metadata(token);f.caption})
        table(columns:t.columns,align:t.at("align",default:auto),table.header(repeat,table.hline(stroke:1pt),
          ..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
        if bits.len()>1{bits.slice(1).join()}
      })
    }else{f}
  }
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==heading and x.numbering==none{link(x.location(),x.body)}else{it}
  }
  doc
  if slots.bibliography!=none and slots.bibliography!=[] {
    named-section([References],render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:3pt))
  }
  if "appendix" in slots {
    let d=slots.appendix
    let parts=if d.func()==[].func(){d.children}else{(d,)}
    let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
    let k=parts.position(root)
    if k!=none and k>0{
      let pre=parts.slice(0,k)
      let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
      parts=anchor+(parts.at(k),)+pre+parts.slice(k+1)
    }
    let start(n,title,tag:none)={
      new()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((0,))
      let letter=numbering("A",n)
      let h=heading(if title==none{[Appendix #letter]}else{[Appendix #letter. #title]},numbering:none)
      show heading:set align(center)
      if tag==none{h}else{[#h#tag]}
    }
    let num=0
    if not parts.any(root){num=1;start(num,none)}
    for x in parts {
      if root(x) {num+=1;start(num,x.body,tag:x.at("label",default:none))}else{
        let letter=numbering("A",calc.max(1,num))
        let serial(k)=[#letter#k]
        set figure(numbering:serial)
        set math.equation(numbering:k=>[(#serial(k))],supplement:[Eq.])
        set heading(numbering:(..a)=>{
          let v=a.pos()
          let below=v.slice(calc.min(1,v.len()))
          if below.len()>0 {serial(numbering("1.1",..below))}else{serial(v.at(0,default:1))}
        })
        x
      }
    }
  }
  if not blind and "acknowledgements" in slots {named-section([Acknowledgements],slots.acknowledgements)}
}
