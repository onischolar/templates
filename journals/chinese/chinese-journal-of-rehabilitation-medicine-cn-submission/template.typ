#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let corrno=str(units.len()+1)
  let names=authors.map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(no)
    if corr.len()>0 and a.at("corresponding",default:false){ids.push(corrno)}
    [#a.name#if ids.len()>0{super(ids.join("，"))}]
  }).join("　")
  let names-en=authors.map(a=>a.at("name_en",default:"")).filter(ok).join(", ")
  let category=g("category")
  let cat-label=(clinical:"临床研究",basic:"基础研究",survey:"调查研究",review:"综述",consensus:"特约稿").at(category,default:"临床研究")
  let compact=category in ("survey","review","consensus")
  let size=if compact{9pt}else{10.5pt}
  let pitch=if compact{14.25pt}else{15.75pt}
  let lead=pitch - size
  let green=rgb("#13825f")
  let row(c,size:9pt,pitch:14.25pt,font:zh-serif,weight:"regular",color:black,pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,fill:color,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - size),spacing:calc.max(1pt,pitch - size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:303mm,margin:(x:22.8mm,top:44mm,bottom:36mm),columns:if category=="consensus"{1}else{2},numbering:none,
    header:context{
      let n=counter(page).get().first()
      if calc.odd(n){align(right,text(font:zh-strong,size:8pt,fill:green)[中国康复医学杂志])}
      else{align(left,text(font:latin-serif,size:8.9pt,style:"italic",fill:green)[Chinese Journal of Rehabilitation Medicine])}
      line(length:100%,stroke:.7pt+green)
    },
    footer:context{
      let n=counter(page).get().first()
      set text(font:latin-serif,size:8pt,weight:"bold")
      align(if calc.odd(n){right}else{left},str(n))
    })
  set columns(gutter:18pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let structured(en:false)={
    let main=s(if en{"abstract-en"}else{"abstract"})
    let extras=("methods","results","conclusion").map(k=>g(k+if en{"_en"}else{"_zh"}))
    let labels=if en{("Method：","Result：","Conclusion：")}else{("方法：","结果：","结论：")}
    if ok(main) or extras.any(ok){
      let font=if en{latin-serif}else if category=="consensus"{zh-kai}else{zh-serif}
      let label-font=if en{latin-sans}else{zh-strong}
      row(if en{[Abstract]}else{[摘要]},font:label-font,color:green,sticky:true)
      if ok(main){
        row([#if extras.any(ok){text(font:label-font,fill:green,if en{"Objective："}else{"目的："})}#main],font:font)
      }
      for (i,x) in extras.enumerate(){
        if ok(x){row([#text(font:label-font,fill:green,labels.at(i))#x],font:font)}
      }
    }
  }
  let english=ok(g("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0 or ("methods_en","results_en","conclusion_en").any(k=>ok(g(k)))
  let has-summary=english or ok(s("abstract")) or meta.keywords_list.len()>0 or ok(g("clc")) or ok(g("doc_code")) or ("methods_zh","results_zh","conclusion_zh").any(k=>ok(g(k)))
  let front={
    row([·#(cat-label)·],font:zh-kai,size:14pt,pitch:19pt,color:green,pos:right,below:10pt)
    let title-size=if compact{16pt}else{21pt}
    row([#meta.title#if not blind and ok(g("funding")){super("*")}],font:zh-serif,weight:"bold",size:title-size,pitch:title-size + 6pt,below:12pt,sticky:true)
    row(names,font:zh-kai,size:10.5pt,pitch:15.75pt,below:8pt,sticky:true)
    if category=="consensus" and not blind and ok(g("expert_roster")){
      for ln in g("expert_roster").split("
").filter(ok){
        row(ln,font:zh-kai,size:9pt,pitch:12pt)
      }
    }
    if has-summary{line(length:100%,stroke:.7pt+green)}
    pad(x:21pt,{
      structured()
      if meta.keywords_list.len()>0{row([#text(font:zh-strong,fill:green)[关键词] #meta.keywords_list.join("；")])}
      let codes=(
        if ok(g("clc")){[#text(font:zh-strong,fill:green)[中图分类号：]#g("clc")]},
        if ok(g("doc_code")){[#text(font:zh-strong,fill:green)[文献标识码：]#g("doc_code")]},
        if not blind and ok(g("article_no")){[#text(font:zh-strong,fill:green)[文章编号：]#g("article_no")]},
      ).filter(ok)
      if codes.len()>0{row(codes.join(h(1em)))}
      if english and (ok(g("title_en")) or ok(names-en)){
        row([#g("title_en")#if ok(names-en){[#if ok(g("title_en")){[/]}#names-en]}],font:latin-serif,weight:"bold",above:9pt,sticky:true)
      }
      structured(en:true)
      let address-en=units.map(translated).filter(x=>x!=none).map(x=>x.name_en).join("; ")
      if english and ok(address-en){row([#text(font:latin-sans,fill:green)[Author's address] #address-en],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#text(font:latin-sans,fill:green)[Key word] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    })
    if has-summary{line(length:100%,stroke:.7pt+green)}
  }
  let notes={
    if not blind{
      if ok(g("doi")){row([DOI:#g("doi")],size:8pt,pitch:11.2pt)}
      if ok(g("funding")){row([\*基金项目：#g("funding")],size:8pt,pitch:11.2pt)}
      if ok(g("fund_contribution")){row([基金负责人贡献：#g("fund_contribution")],size:8pt,pitch:11.2pt)}
      if units.len()>0{row(units.map(u=>[#no(u) #u]).join("；"),size:8pt,pitch:11.2pt)}
      let cs=corr.map(a=>[#a.name#if ok(a.at("email",default:none)){[，#a.email]}]).join("；")
      let contact=if ok(g("corresponding")){g("corresponding")}else{cs}
      if ok(contact){row([#if corr.len()>0{[#corrno ]}通讯作者：#contact],size:8pt,pitch:11.2pt)}
      if ok(g("bio")){row([第一作者简介：#g("bio")],size:8pt,pitch:11.2pt)}
    }
  }
  if category=="consensus"{
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:100%,stroke:.5pt)
      notes
    }))}
    front
  }else if g("front_mode")=="separate"{
    page(columns:1,{
      if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
        line(length:100%,stroke:.5pt)
        notes
      }))}
      front
    })
  }else{
    place(top,scope:"parent",float:true,clearance:9pt,block(width:100%,front))
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:100%,stroke:.5pt)
      notes
    }))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:size,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:size,weight:"regular",fill:green)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none)[#h(0pt)#it.body]
  }else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(position:top,separator:h(.5em))
  show figure.caption:set text(size:9pt,font:zh-strong,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:2.5pt,y:2pt))
  show table:set text(font:zh-serif,size:8pt)
  show table:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(g("conflicts")){row([利益冲突：#g("conflicts")],size:9pt)}
  if not blind and ok(g("ai_disclosure")){row([AI使用声明：#g("ai_disclosure")],size:9pt)}
  if ok(s("bibliography")){
    row([参考文献],font:zh-strong,color:green,size:size,pitch:pitch,above:8pt,below:5pt,sticky:true)
    {
      set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
      render-bib(s("bibliography"),size:8pt,leading:4.6pt,hanging-indent:2em)
    }
  }
}
