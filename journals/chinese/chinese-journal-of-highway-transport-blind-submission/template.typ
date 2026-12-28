#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let cn=latin-serif+zh-serif
  let sans=zh-strong
  let fang=zh-fangsong
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let records=meta.at("affiliations",default:())
  let named=records.filter(r=>not repr(r).starts-with("\""))
  let belongs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let units=authors.map(belongs).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false)==true)
  let name-key(en)=if en{"name_en"}else{"name"}
  let n-stars(a)=if a in contacts{(("*",)*(contacts.position(b=>a==b)+1)).join()}else{""}
  let field(body,size:10.5pt,font:cn,weight:"regular",side:left,leading:4pt,sticky:false)=block(width:100%,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt,overhang:false)
    set align(side);set par(first-line-indent:0pt,spacing:leading,leading:leading,justify:false)
    body
  })
  let centered(body,size:10.5pt,font:cn,weight:"regular",sticky:false)=field(body,size:size,font:font,weight:weight,side:center,sticky:sticky)
  let authors-and-units(en:false)={
    let visible=authors.filter(a=>a.at(name-key(en),default:"")!="")
    if visible.len()>0{
      centered(visible.map(a=>{
        let ids=if units.len()>1{belongs(a).map(u=>str(units.position(t=>t==u)+1)).join(",")}else{""}
        let m=ids+n-stars(a)
        [#a.at(name-key(en))#if m!=""{super(m)}]
      }).join(if en{[, ]}else{[，]}),size:14pt,font:if en{latin-serif}else{fang},sticky:true)
      v(4pt)
      for (i,u) in units.enumerate(){
        let reg=named.find(r=>r.name==u and r.at("name_en",default:"")!="")
        let alt=visible.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==u and v.at("name_en",default:"")!="")
        let line=if not en{u}else if reg!=none{reg.name_en}else if alt!=none{alt.name_en}else{""}
        if line!=""{centered([#if units.len()>1{[#(i+1).#h(.25em)]}#line],size:if en{10.5pt}else{12pt},font:if en{latin-serif}else{cn})}
      }
    }
  }
  let abstract(en:false)=block(width:100%,inset:(x:24pt),breakable:true,{
    let key=if en{"abstract-en"}else{"abstract"}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if key in slots{
      field([#text(font:if en{latin-serif}else{sans},weight:"bold",if en{"Abstract: "}else{"摘 要："})#slots.at(key)],size:if en{10.5pt}else{12pt})
    }
    if kw.len()>0{
      field([#text(font:if en{latin-serif}else{sans},weight:"bold",if en{"Keywords: "}else{"关键词："})#kw.join(if en{"; "}else{"；"})],size:if en{10.5pt}else{12pt})
    }
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:62.35pt,top:72pt,bottom:72pt))
  let en-title=get("title_en")
  if not blind and authors.len()>0{
    centered(meta.title,size:22pt,font:sans,sticky:true)
    v(10pt);authors-and-units()
    if en-title!=""{v(10pt);centered(en-title,size:14pt,font:latin-serif,weight:"bold",sticky:true)}
    v(6pt);authors-and-units(en:true)
    for (k,label) in (("funding","基金项目："),("funding_en","Funding: ")){
      if get(k)!=""{field([#strong(label)#get(k)],size:12pt)}
    }
    if "biography" in slots{field([#strong[作者简介：]#slots.biography],size:12pt)}
    if "author-contact" in slots{field(slots.at("author-contact"),size:12pt)}
    let mails=contacts.filter(a=>a.at("email",default:"")!="")
    if mails.len()>0{field([#strong("* Corresponding author. E-mail address: ")#mails.map(a=>link("mailto:"+a.email,a.email)).join([; ])],size:12pt)}
    pagebreak()
  }
  centered(meta.title,size:22pt,font:sans,sticky:true)
  v(9pt);abstract()
  if en-title!=""{v(9pt);centered(en-title,size:14pt,font:latin-serif,weight:"bold",sticky:true)}
  v(7pt);abstract(en:true)
  if get("received")!=""{v(5pt);field([#strong[Received ]#get("received")],size:10.5pt)}
  if get("clc")!="" or get("doc_code")!=""{
    v(4pt);field([#if get("clc")!=""{[#strong[中图分类号：]#get("clc")#h(2em)]}#if get("doc_code")!=""{[#strong[文献标志码：]#get("doc_code")]}],size:9pt)
  }
  v(9pt)
  block(inset:(x:27.65pt),breakable:true,{
  set text(font:cn,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:3.15pt,spacing:9.15pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    numbering("1.1",p.first()-1,..p.slice(1))
  })
  show heading:set text(font:sans,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(font:zh-kai)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-kai,size:10.5pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:3.15pt,below:3.15pt)
  show heading.where(level:1):set block(above:15.15pt,below:9.15pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:9pt)
    show figure.caption:set align(center)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
    show figure.caption.where(position:top):set block(sticky:true)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption.where(position:top):set text(font:sans,weight:"bold")
    show figure.where(kind:image):f=>block(above:8pt,below:8pt,f)
    show figure.where(kind:image):f=>{
      show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
        let t=b.body.at("children",default:(b.body,)).first().at("text",default:"")
        if t.starts-with("("){b}else{context centered([Fig. #f.caption.counter.display(f.numbering) #b.body],size:9pt,font:latin-serif)}
      }else{b}
      f
    }
    show figure.where(kind:table):f=>context{
      let c=f.body.at("children",default:())
      let n=if f.caption!=none and f.numbering!=none{f.caption.counter.display(f.numbering)}else{[]}
      show table:t=>{
        let h=t.children.at(0,default:none)
        if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
          let count=h.children.len()
          let cont=table.cell(colspan:count,inset:0pt,context if here().page()>f.location().page(){centered([续表 #n],size:9pt);v(5pt,weak:false)})
          block(breakable:t.children.len()>count*8,table(columns:(1fr,)*count,align:t.align,
            table.header(cont,table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt)))
        }else{t}
      }
      block(breakable:true,above:7pt,below:7pt,if f.caption!=none and c.len()==2 and c.first().func()==table{
        f.caption
        {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{
          block(sticky:true,width:100%,above:2pt,{set align(center);text(font:latin-serif,size:9pt)[Table #n #b.body]})
        };c.last()}
        v(3pt);c.first()
        {show block:b=>if b.body.func()==align{b};c.last()}
      }else{f})
    }
    set table(stroke:none,inset:(x:3pt,y:3pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,leading:3pt)
    slots.body
    if not blind and "acknowledgements" in slots{field([致谢],size:12pt,font:sans,sticky:true);slots.acknowledgements}
    if slots.bibliography!=none{
      v(6pt);field([参考文献：],size:14pt,font:sans,sticky:true)
      field([References:],size:12pt,font:latin-serif,weight:"bold",sticky:true)
      render-bib(slots.bibliography,size:10.5pt,leading:6.56pt,entry-spacing:0pt,hanging-indent:17.45pt)
    }
    if "appendix" in slots{{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  })
}
