#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/GB-T-7714%E2%80%942015%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%8C%E5%8D%8A%E8%A7%92%E7%AC%A6%E5%8F%B7%EF%BC%8C%E5%A7%93%E5%90%8D%E4%B8%8D%E5%A4%A7%E5%86%99%EF%BC%8C%E6%97%A0URL%EF%BC%8C%E6%97%A0DOI%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%89/GB-T-7714%E2%80%942015%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%8C%E5%8D%8A%E8%A7%92%E7%AC%A6%E5%8F%B7%EF%BC%8C%E5%A7%93%E5%90%8D%E4%B8%8D%E5%A4%A7%E5%86%99%EF%BC%8C%E6%97%A0URL%EF%BC%8C%E6%97%A0DOI%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%89.csl")
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let body-size=10pt
  let pitch=17pt
  let lead=pitch - body-size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:595.28pt,height:836.22pt,margin:(x:56.7pt,top:70pt,bottom:52pt),
    header-ascent:12pt,footer-descent:15pt,
    header:context if here().page()>1{
      align(if calc.odd(here().page()){right}else{left},text(font:zh-sans,size:9pt,
        if calc.odd(here().page()){meta.title}else{[北京电影学院学报]}))
    },
    footer:context align(if calc.odd(here().page()){right}else{left},
      text(font:latin-serif,size:10pt)[| #counter(page).get().first() |]))
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else if p.len()==4{[（#i）]}
    else{[#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,pad(left:if h.level==1{0pt}else{1em},
        text(font:zh-serif,size:if h.level==1{11pt}else{body-size},weight:"bold",[#n#if h.numbering!=none and h.numbering!=nfmt {[ ]}#h.body])))
    })
  }
  let full(c,font:zh-serif,size:body-size,weight:"regular",where:left,gap:lead)=block(width:100%,above:gap,below:gap,align(where,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
    c
  }))
  let field(label,value)=if value not in (none,[], ""){
    full([#strong(label)#value])
  }
  let identity=not meta.is_blind and (
    authors.len()>0 or g("submission_time")!="" or g("author_bio")!="" or g("contact")!="" or
    g("contact_email")!="" or g("funding")!="" or g("word_count")!="")
  if identity{
    full([投稿信息],font:zh-sans,size:14pt,where:center,gap:8pt)
    field([投递时间：],g("submission_time"))
    field([文章名：],meta.title)
    if authors.len()>0{
      for a in authors{
        full([#a.name#if a.affiliation_list.len()>0{[　#a.affiliation_list.map(u=>u.name).dedup().join("；")]}])
      }
    }
    field([职称/学历：],g("author_bio"))
    field([项目信息：],g("funding"))
    field([手机号：],g("contact"))
    let emails=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>a.email)
    if g("contact_email")!=""{emails.push(g("contact_email"))}
    field([电子邮箱：],emails.dedup().join("；"))
    field([字数：],g("word_count"))
    v(pitch)
    line(length:100%,stroke:.4pt)
    v(pitch)
  }
  full(meta.title,font:zh-sans,size:28pt,weight:"regular",gap:10pt)
  if g("subtitle")!=""{full([——#g("subtitle")],font:zh-sans,size:16pt,gap:6pt)}
  if authors.len()>0{full([○ #authors.map(a=>a.name).join("　")],size:10pt,where:right,gap:17pt)}
  if has("abstract"){field([摘　要：],s("abstract"))}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("　"))}
  if has("abstract") or meta.keywords_list.len()>0{v(pitch)}
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  let flatten-note(c)={
    if c.func()==footnote{flatten-note(c.body)}
    else if c.func()==[].func(){c.children.map(flatten-note).join()}
    else if c.func()==strong{strong(flatten-note(c.body))}
    else if c.func()==emph{emph(flatten-note(c.body))}
    else if c.func()==link{if c.dest in native{flatten-note(c.body)}else{link(c.dest,flatten-note(c.body))}}
    else{c}
  }
  let end-counter=counter("bfa-endnotes")
  let anchor(n)=label("bfa-note-"+str(n))
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),numbering("[1]",n)))
      [#metadata((n:n,body:flatten-note(f.body))) <bfa-endnote>]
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
    else if c.func()==link{if c.dest in native{render-endnotes(c.body)}else{link(c.dest,render-endnotes(c.body))}}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show footnote:f=>note-mark(f)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set text(size:9pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure:set block(above:pitch,below:pitch)
  set table(align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  render-endnotes(s("body"))
  if has("appendix"){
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
        render-endnotes(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  context{
    let notes=query(<bfa-endnote>)
    if not other-style {for e in slots.bib_entries{if e.at("target",default:none)!=none{[#metadata(none)#label(e.target)]}}}
    if notes.len()>0{
      block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:8pt,weight:"bold")[注释：])
      columns(2,gutter:18pt,{
        set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,hanging-indent:1.7em,leading:4pt,spacing:4pt)
        for e in notes{
          let n=e.value.n
          [#metadata(none)#anchor(n)#link(e.location(),numbering("[1]",n)) #h(.25em)#e.value.body]
          parbreak()
        }
      })
    }
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
}
