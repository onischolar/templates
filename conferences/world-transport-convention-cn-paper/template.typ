#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let full=g("document_part",d:"full")=="full"
  let who=g("corresponding_author_number",d:1)
  let contact=authors.at(who - 1,default:none)
  let unit(a)=a.affiliation_list.filter(u=>has(u.name))
  let units=authors.map(unit).flatten().map(u=>u.name).dedup()
  let unit-index(u)=units.position(x=>x==u.name)+1
  let names(en:false)={
    authors.enumerate().filter(((i,a))=>not en or has(a.at("name_en",default:""))).map(((i,a))=>{
      let nn=if en{a.at("name_en",default:"")}else{a.name}
      let marks=(if i==who - 1{"*"}else{""})+unit(a).map(u=>str(unit-index(u))).join(",")
      [#nn#if marks!=""{super(marks)}]
    }).join(if en{", "}else{"，"})
  }
  let affiliations(en:false)={
    for (i,n) in units.enumerate(){
      let match=authors.map(unit).flatten().find(u=>u.name==n and (not en or has(u.at("name_en",default:""))))
      if match!=none{
        block(width:100%,align(center,[#(i+1). #if en{match.name_en}else{match.name}]))
      }
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let mat=s("body")
  let parts=if mat==none{()}else{mat.at("children",default:(mat,))}
  let h1=parts.find(p=>p.func()==heading and p.at("depth",default:1)==1)
  let zero=h1!=none and h1.body in ([引言],[绪论],[Introduction],[INTRODUCTION])
  set heading(numbering:(..n)=>{
    let a=n.pos()
    numbering("1.1",calc.max(0,a.first() - if zero{1}else{0}),..a.slice(1))
  })
  set math.equation(numbering:"(1)")
  show:oni-figures
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:6pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  let front-notes=state("wtc-front-notes",())
  let symbol(_)="*"
  let corresponding()=if contact!=none and has(contact.at("email",default:"")){
    show footnote:it=>if it.numbering==symbol{[]}else{it}
    block(height:0pt,footnote(numbering:symbol,text(size:9pt,[通信作者：#contact.name，#contact.email])))
  }
  let float-note(it)=context{
    front-notes.update(notes=>notes+(it.body,))
    super(str(counter(footnote).at(it.location()).first()))
  }
  let after-float()=context{
    corresponding()
    let notes=front-notes.get()
    if notes.len()>0 or (contact!=none and has(contact.at("email",default:""))){
      counter(footnote).update(0)
    }
    for note in notes{
      show footnote:it=>[]
      block(height:0pt,footnote(note))
    }
  }

  set page(paper:if full{"us-letter"}else{"a4"},columns:if full{2}else{1},
    margin:(top:25.4mm,bottom:if full{19.25mm}else{25.4mm},left:31.75mm,right:31.75mm),header:none,footer:none)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt)
  show heading:it=>context{
    block(width:100%,above:6pt,below:6pt,sticky:true,{
      set text(font:if it.level<=2{zh-sans}else{zh-kai},size:if it.level==1{14pt}else{12pt},weight:"regular")
      set par(first-line-indent:0pt,justify:false)
      if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.35em)#it.body]}else{it.body}
    })
  }
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular")
  set figure.caption(separator:[ ])
  let short-content(v,en:false)={
    let prompt(k)=if en{text(style:"italic",[Short abstracts must not contain #k. The following content is retained for review.])}else{text(style:"italic",[短摘要不得包含#k。以下内容保留供核对。])}
    show figure.where(kind:image):it=>{block(sticky:true,prompt(if en{"figures"}else{"插图"}));it}
    show figure.where(kind:table):it=>{block(sticky:true,prompt(if en{"tables"}else{"表格"}));it}
    show math.equation.where(block:true):it=>{block(sticky:true,prompt(if en{"equations"}else{"公式"}));it}
    v
  }
  let cn-front()={
    set par(justify:false,first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
    if has(meta.title){block(width:100%,align(center,text(font:zh-sans,size:22pt,weight:"bold",meta.title)));v(6pt)}
    if named and authors.len()>0{
      block(width:100%,align(center,text(font:zh-kai,size:14pt,names())))
      if units.len()>0{v(6pt);text(font:zh-kai,size:10.5pt,affiliations())}
    }
  }
  let cn-abstract(v,keys:true,float:false,short:true)={
    if has(v){
      block(width:100%,above:6pt,{
        set text(font:zh-kai,size:10.5pt)
        set par(first-line-indent:0pt,justify:true,leading:5.1pt,spacing:if short{5.1pt}else{10pt})
        let body=if short{short-content(v)}else{v}
        if float{show footnote:it=>float-note(it);[#text(font:zh-sans,weight:"bold",[摘  要：])#body]}else{[#text(font:zh-sans,weight:"bold",[摘  要：])#body]}
      })
    }
    if keys and meta.keywords_list.len()>0{
      block(width:100%,above:6pt,below:6pt,sticky:true,{
        set text(font:zh-kai,size:10.5pt)
        set par(first-line-indent:0pt,justify:true)
        [#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("；")]
      })
    }
  }
  let en-front(float:false)={
    if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(a=>has(a.at("name_en",default:""))){
      set text(font:latin-serif,size:10.5pt,lang:"en")
      set par(justify:false,first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
      if has(g("title_en")){v(8pt);block(width:100%,align(center,text(size:14pt,weight:"bold",g("title_en"))))}
      if named and authors.any(a=>has(a.at("name_en",default:""))){block(width:100%,align(center,names(en:true)))}
      if named{affiliations(en:true)}
      if has(s("abstract-en")){
        block(width:100%,above:6pt,{
          set par(justify:true,first-line-indent:0pt)
          if float{show footnote:it=>float-note(it);[*Abstract:* #short-content(s("abstract-en"),en:true)]}else{[*Abstract:* #short-content(s("abstract-en"),en:true)]}
        })
      }
      if meta.keywords_en_list.len()>0{
        block(width:100%,above:6pt,sticky:true,[*Keywords:* #meta.keywords_en_list.join("; ")])
      }
    }
  }
  let front(float:false)={cn-front();cn-abstract(s("abstract"),float:float);en-front(float:float)}
  if full{
    context{
      if oni-exceeds-page(front(),columns:1,share:.55){
        page(columns:1,{corresponding();counter(footnote).update(0);front()})
      }else{
        place(top,scope:"parent",float:true,clearance:8pt,front(float:true))
        after-float()
      }
    }
    s("body")
  }else{
    corresponding()
    counter(footnote).update(0)
    if has(s("body")) or (not has(s("abstract")) and not has(s("abstract-en"))){cn-front();cn-abstract(s("body"),short:false)}
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("tables");s("figures")
  if named{sec("acknowledgements",[致谢]);sec("funding",[基金资助])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[作者贡献])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[利益冲突])
  sec(if named{"ethics"}else{"anonymous-ethics"},[伦理声明])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[数据可用性])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[人工智能使用声明])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[附录])
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:1.5pt,sticky:true,text(font:zh-sans,size:14pt,[附录 #letter　#it.body]))
        if cuts.len()==0{heading(level:1)[补充材料]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[补充材料])
  if has(s("bibliography")) or has(s("bib_manual")){
    {show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,text(font:zh-sans,size:12pt,it.body));heading(numbering:none)[参考文献：]}
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)}else{s("bib_manual")}
  }
  if not full and (has(s("abstract")) or has(s("abstract-en"))){
    let short-head()={block(width:100%,above:18pt,below:12pt,sticky:true,text(font:zh-sans,size:14pt,[短摘要（用于投稿系统）]));cn-front()}
    context block(width:100%,sticky:true,breakable:oni-exceeds-page(short-head()),short-head())
    cn-abstract(s("abstract"))
    en-front()
  }
}
