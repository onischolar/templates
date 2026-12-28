#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=12.6pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:185mm,height:260mm,margin:(x:25mm,y:30mm),numbering:"1")
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let centered(c,font:zh-sans,size:12pt,weight:"regular",gap:pitch)=block(width:100%,above:gap,below:gap,sticky:true,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,c)=if c not in (none,"",[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      [#strong(label)#c]
    })
  }
  if not meta.is_blind and (authors.len()>0 or g("funding")!="" or g("corresponding_author")!=""){
    centered(meta.title,font:zh-sans,size:22pt,weight:"bold")
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      field([作者姓名：],authors.map(a=>a.name).join("；"))
      field([出生年：],g("birth_year"))
      field([性别：],g("gender"))
      field([籍贯：],g("native_place"))
      let entries=authors.filter(a=>a.affiliation_list.len()>0).map(a=>[#a.name：#a.affiliation_list.map(u=>u.name).dedup().join("；")])
      if entries.len()>0{field([作者单位：],entries.join(linebreak()))}
      field([职称：],g("academic_title"))
      field([研究方向：],g("research_interests"))
      field([联系方式：],g("contact"))
      let emails=authors.filter(a=>a.at("email",default:"") not in ("",none)).map(a=>[#a.name：#a.email])
      if emails.len()>0{field([电子邮箱：],emails.join("；"))}
      field([通讯作者：],g("corresponding_author"))
      field([基金项目：],g("funding"))
      if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
    }
    pagebreak(weak:true)
  }
  centered(meta.title,font:zh-sans,size:22pt,weight:"bold")
  {
    set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3.96pt,spacing:3.96pt,justify:true)
    if has("abstract"){[#text(font:zh-sans,weight:"bold")[摘　要：]#s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")];parbreak()}
    if g("classification")!=""{[#text(font:zh-sans)[中图分类号：]#g("classification")#h(2em)#text(font:zh-sans)[文献标识码：]A]}
  }
  let section(..n)={
    let p=n.pos()
    let x=p.last()
    if p.len()==1{[#numbering("一",x)、]}
    else if p.len()==2{[（#numbering("一",x)）]}
    else if p.len()==3{[#x. ]}
    else{[（#x）]}
  }
  set heading(numbering:section)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      pad(left:2em,text(font:if h.level<=2{zh-sans}else{zh-serif},
        size:if h.level==1{12pt}else{size},weight:if h.level==1{"bold"}else{"regular"},[#n#h.body]))
    })
  }
  let end-counter=counter("ietr-endnotes")
  let anchor(n)=label("ietr-note-"+str(n))
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),numbering("①",n)))
      [#metadata((n:n,body:f.body)) <ietr-endnote>]
    }
  }
  set footnote.entry(separator:none,gap:0pt,clearance:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item,par){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{note-mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==par{par(render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show footnote:f=>note-mark(f)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table):f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  set table(stroke:(x,y)=>(top:.35pt,bottom:.35pt,left:if x==0{none}else{.35pt},right:none),inset:(x:3pt,y:3.1pt))
  show table.cell:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  render-endnotes(s("body"))
  if has("appendix"){
    block(width:100%,above:pitch,below:pitch,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      let lang = str(meta.at("lang",default:"zh-CN"))
      if lang in ("zh-TW","zh-HK","zh-Hant") { [本刊不設附錄。附錄內容仍保存在原稿件中，請將投稿所需材料移入正文。] }
      else if lang.starts-with("zh") { [本刊不设附录。附录内容仍保存在原稿件中，请将投稿所需材料移入正文。] }
      else { [This journal does not accept appendices. The appendix remains in your manuscript; move any material needed for submission into the main text.] }
    })
  }
  context{
    let notes=query(<ietr-endnote>)
    if notes.len()>0{
      block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:8pt)[注释：])
      set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
      for e in notes{
        let n=e.value.n
        [#metadata(none)#anchor(n)#link(e.location(),numbering("①",n)) #h(.35em)#e.value.body]
        parbreak()
      }
    }
  }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:8pt)[参考文献：])
    render-bib(s("bibliography"),size:8pt,leading:4pt,hanging-indent:1em)
  }
  if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:11pt,weight:"bold")}
  if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
  field([Key words: ],meta.keywords_en_list.join("; "))
}
