
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k)=meta.at(k,default:"")
  let cn=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let kai=zh-kai+latin-serif
  let authors=if meta.is_blind{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let mid(body,font,size,pitch)=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:false)
    text(font:font,size:size,body)
  }))
  let field(label,body)=block(width:100%,{
    set text(font:kai)
    [#text(font:hei,label)#body]
  })
  
  set footnote.entry(indent:0pt,gap:4pt,clearance:5pt)
  show footnote.entry:set text(size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show footnote.entry:it=>context{
    let loc=it.note.location()
    let later=query(selector(footnote).after(loc,inclusive:false)).any(n=>n.location().page()==loc.page())
    let line=block(width:100%,{
      link(loc,numbering(it.note.numbering,..counter(footnote).at(it.note.location())))
      h(2em)
      it.note.body
    })
    if later{line}else{pad(bottom:11pt,line)}
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:25.5mm,right:31.5mm,top:36mm,bottom:33mm),
    header-ascent:2.6mm,footer-descent:1mm,
    header:context{

      let p=counter(page).get().first()
      if p==1{
        if get("issue")!=""{move(dy:2.5pt,align(right,text(font:hei,size:9pt,get("issue"))))}
      }else{
        let title=if get("short_title")==""{meta.title}else{get("short_title")}
        align(center,text(font:hei,size:9.5pt,[#if names.len()>0{[#names.join("、")：]}#title]))
      }
    },
    footer:context{
      let p=counter(page).get().first()
      align(if calc.odd(p){right}else{left},move(dy:-11.3pt,text(font:latin-serif,size:9pt,"- "+str(p)+" -")))
    })
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  v(36pt)
  mid(meta.title,hei,18pt,22pt)
  v(18pt)
  if get("subtitle")!=""{mid([——#get("subtitle")],hei,16pt,20pt);v(18pt)}
  if names.len()>0{mid(names.map(n=>box(n)).join([　　]),kai,14pt,18pt);v(18pt)}
  if "abstract" in slots{field([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("　"))}
  if not meta.is_blind{
    if get("funding")!=""{
      block(width:100%,above:9pt,{
        set text(size:9.5pt)
        set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt)
        [［资助项目］ #get("funding")]
      })
    }
    if authors.len()>0{
      block(width:100%,above:9pt,{
        set text(size:9.5pt)
        set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt)
        let items=authors.map(a=>[ #a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("；")]}#if a.at("email",default:"")!=""{[，电子邮箱：#a.email]}])
        [［作者信息］#items.join([；])。]
      })
    }
  }
  if get("clc")!="" or get("document_code")!=""{
    block(width:100%,{
      set text(font:kai)
      if get("clc")!=""{[#text(font:hei)[中图分类号：]#get("clc")]}
      if get("document_code")!=""{[#h(1em)#text(font:hei)[文献标识码：]#get("document_code")]}
    })
  }
  set heading(numbering:(..args)=>{
    let ns=args.pos();let n=ns.last()
    if ns.len()==1{numbering("一、",n)}else if ns.len()==2{numbering("（一）",n)}
    else if ns.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  })
  show heading.where(level:2):set block(above:0pt,below:0pt,sticky:true)
  show heading.where(level:4):set block(above:0pt,below:0pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(font:hei,size:14pt,weight:"regular")
  show heading.where(level:1):set block(above:14pt,below:14pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:28pt,spacing:28pt)
  show heading.where(level:2):set text(font:hei,size:12pt,weight:"regular")
  show heading.where(level:2):set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
  show heading.where(level:4):set text(font:kai,size:12pt,weight:"regular")
  show heading.where(level:3): h => context {
    text(font:kai,size:12pt,weight:"regular",[#counter(heading).display(h.numbering)#h.body。])
  }
  set math.equation(numbering:"（1）",number-align:right)
  set figure(gap:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:hei,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.5pt,inset:(x:2.5pt,y:3.1pt),align:center)
  show table:set text(size:9.5pt)
  show table:t=>{
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1.5pt)))
    }else{t}
  }
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  oni-run-in-headings(slots.at("body",default:[]), levels: (3,))
  if "appendix" in slots{
    let appendix-content = slots.appendix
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
        oni-run-in-headings(appendix-content, levels: (3,))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  let entries=slots.at("bib_entries",default:())
  if entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    block(width:100%,above:18pt,{
      set text(size:9.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt)
      [#h(2em)#text(font:hei,weight:"bold")[参考文献]]
      parbreak()
    {set par(first-line-indent:(amount:2em,all:true),leading:8.5pt,spacing:8.5pt);slots.at("bib_manual", default: none)}
      let prefs=("zh","ja","en","ru")
      let numbered=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%8F%E6%B5%8E%E7%A0%94%E7%A9%B6/%E7%BB%8F%E6%B5%8E%E7%A0%94%E7%A9%B6.csl") and entries.any(e=>e.label!=none)
      let ordered=if numbered {entries}else{entries.sorted(key:e=>{let rank=prefs.position(l=>l==e.lang);if rank==none{4}else{rank}})}
      for e in ordered{
        h(2em)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if numbered and e.label!=none {e.label;h(.4em)}
        e.body
        parbreak()
      }
    })
  }
  if get("title_en")!="" or "abstract-en" in slots or meta.at("keywords_en_list",default:()).len()>0 or get("jel")!=""{
    pagebreak(weak:true)
    if get("title_en")!=""{mid(strong(get("title_en")),latin-serif,14pt,18pt)}
    if not meta.is_blind{
      let membership(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
      let units=authors.map(membership).flatten().dedup()
      let english-unit(u)=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(v=>v.at("name",default:"")==u).map(v=>v.at("name_en",default:"")).find(v=>v!="")
      let explicit=get("affiliations_en").split(regex("[;；]")).filter(x=>x!="")
      let en-units=if explicit.len()==units.len(){explicit}else{units.map(u=>{let en=english-unit(u);if en==none{u}else{en}})}
      let an=authors.filter(a=>a.at("name_en",default:"")!="").map(a=>{
        let i=membership(a).map(v=>str(units.position(u=>u==v)+1)).join(",")
        [#a.name_en#if i!="" and en-units.len()==units.len(){super(i)}]
      })
      if an.len()>0{
        v(10.5pt);mid(an.join("　"),latin-serif,12pt,18pt)
        if en-units.len()>0 and en-units.len()==units.len(){
          mid([( #en-units.enumerate().map(((i,u))=>[#str(i+1). #u]).join([；]) )],latin-serif,12pt,18pt)
        }
        v(10.5pt)
      }
    }
    set text(font:latin-serif,size:9.5pt,lang:"en")
    set par(first-line-indent:(amount:2em,all:true),leading:8.5pt,spacing:8.5pt,justify:true)
    if "abstract-en" in slots{[#strong[Summary: ]#slots.at("abstract-en")];parbreak()}
    if meta.at("keywords_en_list",default:()).len()>0{[#strong[Keywords: ]#meta.keywords_en_list.join("; ")];parbreak()}
    if get("jel")!=""{[JEL Classification: #get("jel")]}
  }
}
