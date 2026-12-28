#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  let m(key,default:"")=meta.at(key,default:default)
  let s(key)=slots.at(key,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",default:false)
  let people=if blind {()} else {m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).filter(x=>has(x.name))
  let shared=people.map(units).flatten()
  let keys=shared.map(x=>x.name).dedup()
  let number(k)=str(keys.position(x=>x==k)+1)
  let (serif,latin)=(zh-serif,latin-serif)
  let hei=zh-sans
  let (body-size,note,pitch)=(10.5pt,9pt,15.7pt)
  let margin=20mm
  let rows(key)=m(key).split("\n").map(row=>row.split("|")).filter(row=>row.len()==2 and has(row.last()))
  let row-value(items,key)={
    let hit=items.find(v=>v.first()==key)
    if hit==none {""} else {hit.last()}
  }
  let authors(english)={
    let attr=if english {"name_en"} else {"name"}
    people.filter(a=>has(a.at(attr,default:""))).map(a=>{
      let nums=units(a).map(u=>number(u.name)).dedup()
      [#a.at(attr)#if nums.len()>0 {super(nums.join(","))}]
    }).join(if english {[, ]} else {[，]})
  }
  let affils(english)={
    let vals=keys.map(k=>{
      let value=if english {shared.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(value) {[#number(k). #value]} else {[]}
    }).filter(has)
    if vals.len()>0 {[(#vals.join(if english {[; ]} else {[；]}))]} else {[]}
  }
  let tagged(k,v)=if has(v) {[#strong(k)#v]} else {[]}
  let date=(tagged([收稿日期：],m("received")),tagged([修订日期：],m("revised"))).filter(has).join([；])
  let fund=tagged([基金项目：],m("funding"))
  let journal=[塑 性 工 程 学 报]
  let part(k,a,b)=if has(m(k)) {[#a#m(k)#b]} else {[]}
  let short-name=if people.len()>0 {
    [#people.first().name#if people.len()>1 {[，等]}：]
  } else {[]}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:margin,columns:2,header-ascent:6%,footer-descent:18%,
    header:context {
      let pn=counter(page).get().first()
      set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
      set text(font:serif,size:9pt)
      if pn==1 {
        move(dy:21pt,{
          grid(columns:(1fr,2.8fr,1fr),align:(left,center,right),
            [#part("issue_volume",[第],[卷]) #part("issue_number",[第],[期])],
            text(size:14pt,journal),
            [#part("issue_volume",[Vol. ],[]) #part("issue_number",[No. ],[])])
          v(5pt)
          grid(columns:(1fr,2.8fr,1fr),align:(left,center,right),
            [#part("issue_year",[],[ 年]) #part("issue_month",[],[ 月])],
            text(font:latin,size:12pt,[JOURNAL OF PLASTICITY ENGINEERING]),
            [#part("issue_year",[],[]) #part("issue_month",[/],[])])
          v(2pt)
          line(length:100%,stroke:.45pt)
        })
      } else {
        let even=calc.rem(pn,2)==0
        grid(columns:(.8fr,4.6fr,.8fr),align:(left,center,right),
          if even {str(pn)} else {part("issue_number",[第],[期])},
          if even {journal} else {[#short-name#m("title")]},
          if even {part("issue_volume",[第],[卷])} else {str(pn)})
        v(2pt)
        line(length:100%,stroke:.45pt)
      }
    })
  set columns(gutter:22.7pt)
  set text(font:serif,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - body-size,spacing:pitch - body-size,justify:true)
  show raw.where(block:true):oni-raw-block
  let center-row(content,size,font,above:0pt,after:0pt,bold:false,step:16.55pt)=if has(content) {
    block(width:100%,sticky:true,above:above,below:after,{
      set par(first-line-indent:0pt,leading:calc.max(2pt,step - size),spacing:0pt,justify:false)
      align(center,text(content,font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold {"bold"} else {"regular"}))
    })
  }
  let field(title,value,english:false)=if has(value) {
    let fs=if english {9.5pt} else {9pt}
    block(width:100%,above:6pt,below:0pt,{
      set text(font:if english {latin} else {serif},size:fs,top-edge:fs,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:15pt - fs,spacing:15pt - fs,justify:true)
      strong(title)
      value
    })
  }
  let zn=m("keywords_list",default:())
  let en=m("keywords_en_list",default:())
  let front=block(width:100%,{
    v(65pt)
    center-row(m("title"),20pt,hei,bold:true,after:16pt,step:25pt)
    if not blind {
      center-row(authors(false),11pt,serif,above:9pt,after:10pt)
      pad(x:21.25pt,center-row(affils(false),9pt,serif,step:17.4pt,after:9pt))
    }
    field([摘　要：],s("abstract"))
    if zn.len()>0 {field([关键词：],zn.join("；"))}
    let classes=(tagged([中图分类号：],m("clc")),tagged([文献标识码：],m("document_code")),if not blind {tagged([文章编号：],m("article_number"))} else {[]}).filter(has)
    if classes.len()>0 {field([],classes.join([　　　　]))}
    center-row(m("title_en"),12pt,latin,bold:true,above:10pt,after:8pt,step:17pt)
    if not blind {
      center-row(authors(true),11.5pt,latin,above:6pt,after:8pt,step:21pt)
      pad(x:21.25pt,center-row(affils(true),9.5pt,latin,step:17.4pt,after:9pt))
    }
    field([Abstract: ],s("abstract-en"),english:true)
    if en.len()>0 {field([Key words: ],en.join("; "),english:true)}
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let counter-value=counter(heading).at(it.location())
    let intro=it.level==1 and counter-value==(1,) and it.body.has("text") and it.body.text in ("引言","绪论")
    if intro {
      block(width:100%,sticky:true,above:7pt,below:5.2pt,text(font:hei,size:12pt,weight:"bold",it.body))
      counter(heading).update(0)
    }
    else {
      let printed=if it.numbering==none {[]} else {numbering(it.numbering,..counter-value)}
      let size=if it.level==1 {12pt} else {10.5pt}
      block(width:100%,sticky:true,above:7.8pt,below:7.8pt,{
        set par(first-line-indent:0pt,justify:false)
        text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#printed#if has(printed) {h(.7em)}#it.body])
      })
    }
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let figures-en=rows("figure_titles_en")
  let tables-en=rows("table_titles_en")
  let parts-zh=rows("figure_parts_zh")
  let parts-en=rows("figure_parts_en")
  show figure.caption:it=>context {
    let tab=it.kind==table
    let n=if it.numbering==none {""} else {str(numbering(it.numbering,..it.counter.get()))}
    let english=row-value(if tab {tables-en} else {figures-en},n)
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
      text(font:hei,size:9pt,weight:"bold",[#it.supplement#if has(n) {h(.26em);n}#h(.55em)#it.body])
      let multi=not tab and has(n) and it.supplement==[图]
      let pzh=if multi {row-value(parts-zh,n)} else {""}
      let pen=if multi {row-value(parts-en,n)} else {""}
      if has(pzh) {linebreak();text(font:serif,size:9pt,pzh)}
      if has(english) {linebreak();text(font:latin,size:9pt,weight:"bold",[#(if tab {"Tab."} else {"Fig."}) #n #english])}
      if has(english) and has(pen) {linebreak();text(font:latin,size:9pt,pen)}
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.where(kind:image):it=>context {
    if it.placement!=none {set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
  set table(stroke:none,inset:(x:3.5pt,y:2.7pt),align:center+horizon)
  show table:it=>{
    let head=it.children.first(default:none)
    if head!=none and head.func()==table.header and not it.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=it.fields()
      let body=args.remove("children")
      table(..args,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt),
        repeat:head.at("repeat",default:true)),..body.slice(1),table.hline(stroke:.75pt))
    } else {it}
  }
  show table:set text(font:latin+serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let article()={
    s("body")
    let bib=slots.at("bib_entries",default:())
    if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:15.6pt,below:9pt,text(font:hei,size:9pt,weight:"bold",[参考文献]))
      set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:18pt,leading:7.55pt,spacing:7.55pt,justify:true)
      let counterparts=rows("references_en")
      {slots.at("bib_manual", default: none)}; for (i,e) in bib.enumerate() {
        [#e.label#h(.55em)#e.body#if e.target!=none {label(e.target)}]
        let translation=if not e.lang.starts-with("en") {row-value(counterparts,str(i+1))} else {""}
        if has(translation) {linebreak();text(font:latin,translation)}
        parbreak()
      }
    }
  }
  show footnote.entry:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let administrative-foot()=if not blind {
    let person=people.first(default:none)
    let match=m("corresponding")
    let corr=people.find(a=>has(match) and a.name==match)
    let info(a,detail,role)=if a!=none and (has(detail) or has(a.at("email",default:""))) {
      [#strong(role)#a.name#if has(detail) {[，#detail]}#if has(a.at("email",default:"")) {[；E-mail：#a.email]}]
    } else {[]}
    let notes=(fund,info(corr,m("corresponding_bio"),[通信作者：]),info(person,m("first_bio"),[第一作者：]),date).filter(has)
    if notes.len()>0 {
      block(above:0pt,below:0pt,footnote(numbering:(_)=>[],notes.join(linebreak())))
      counter(footnote).update(0)
    }
  }
  context {
    if measure(front,width:170mm).height < 23cm {
      place(top,scope:"parent",float:true,clearance:14pt,front)
      administrative-foot()
      article()
    } else {
      set page(columns:1)
      administrative-foot()
      front
      set page(columns:2)
      article()
    }
  }
  if has(s("appendix")) {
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
}
