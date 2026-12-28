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
  let (body-size,pitch)=(10.5pt,16pt)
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
    }).join(if english {[, ]} else {[，#h(.15em)]})
  }
  let affils(english)={
    let vals=keys.map(k=>{
      let value=if english {shared.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(value) {[#number(k). #value]} else {[]}
    }).filter(has)
    if vals.len()>0 {[(#vals.join(if english {[; ]} else {[；]}))]} else {[]}
  }
  let tagged(k,v)=if has(v) {[#text(k,font:hei,weight:"bold")#v]} else {[]}
  let date=tagged([收稿日期：],m("received"))
  let fund=tagged([基金项目：],m("funding"))
  let journal=[焊　接　学　报]
  let part(k,a,b)=if has(m(k)) {[#a#m(k)#b]} else {[]}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:95pt,bottom:52.4pt,x:55.3pt),columns:2,
    header-ascent:20%,footer-descent:20%,header:context {
      set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
      set text(font:zh-fangsong,size:10.5pt)
      let vol=part("issue_volume",[第 ],[ 卷])
      let issue=part("issue_number",[第 ],[ 期])
      move(dy:16pt,{
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),[#vol #issue],
        text(size:14pt,journal),[#part("issue_volume",[Vol. ],[])#part("issue_number",[(],[)])#part("print_pages",[:],[])])
      v(7.7pt)
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),
        [#part("issue_year",[],[ 年]) #part("issue_month",[],[ 月])],
        text(font:latin,size:10.5pt,[TRANSACTIONS OF THE CHINA WELDING INSTITUTION]),
        [#m("issue_date_en")])
      v(14.2pt)
      line(length:100%,stroke:.5pt)
      v(4.4pt)
      line(length:100%,stroke:.5pt)
      })
    })
  set columns(gutter:21.2pt)
  set text(font:serif,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - body-size,spacing:pitch - body-size,justify:true)
  show raw.where(block:true):oni-raw-block
  let center-row(content,size,font,above:0pt,after:0pt,bold:false,step:16.55pt)=if has(content) {
    block(width:100%,sticky:true,above:above,below:after,{
      set par(first-line-indent:0pt,leading:calc.max(2pt,step - size),spacing:0pt,justify:false)
      align(center,text(content,font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold {"bold"} else {"regular"}))
    })
  }
  let field(title,value,english:false,step:16pt)=if has(value) {
    let fs=9pt
    block(width:100%,above:6pt,below:0pt,{
      set text(font:if english {latin} else {serif},size:fs,top-edge:fs,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs,justify:true)
      if english {strong(title)} else {text(title,font:hei,weight:"bold")}
      value
    })
  }
  let innovations(k)=m(k).split("\n").filter(has).map(t=>text(t)).join(linebreak())
  let zn=m("keywords_list",default:())
  let en=m("keywords_en_list",default:())
  let front=block(width:100%,{
    v(39.6pt)
    center-row(m("title"),22pt,hei,bold:true,after:15.6pt,step:28pt)
    if not blind {
      center-row(authors(false),14pt,zh-kai,after:7.8pt,step:18pt)
      center-row(affils(false),9pt,serif,step:16pt,after:7.8pt)
    }
    pad(x:1em,{
      field([摘要：],s("abstract"),step:14pt)
      field([创新点：],innovations("innovations"))
      if zn.len()>0 {field([关键词：],zn.join("；"))}
      let classes=(tagged([中图分类号：],m("clc")),tagged([文献标识码：],m("document_code")),if not blind {tagged([doi: ],m("doi"))} else {[]}).filter(has)
      if classes.len()>0 {field([],classes.join([　　　　]))}
    })
    center-row(m("title_en"),16pt,latin,bold:true,above:15.65pt,step:16pt)
    if not blind {
      center-row(authors(true),14pt,latin,above:7.85pt,step:16pt)
      pad(x:2em,center-row(affils(true),9pt,latin,step:16pt))
    }
    pad(x:1em,{
      field([Abstract: ],s("abstract-en"),english:true)
      field([Innovations: ],innovations("innovations_en"),english:true)
      if en.len()>0 {field([Key words: ],en.join("; "),english:true)}
    })
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let counter-value=counter(heading).at(it.location())
    let intro=it.level==1 and counter-value==(1,) and it.body.has("text") and it.body.text in ("序言","引言","绪论")
    let printed=if intro {[0]} else if it.numbering==none {[]} else {numbering(it.numbering,..counter-value)}
    let size=if it.level==1 {14pt} else {10.5pt}
    let style=if it.level==1 {zh-fangsong} else if it.level==2 {hei} else {serif}
    block(width:100%,sticky:true,above:8pt,below:5.5pt,{
      set par(first-line-indent:0pt,justify:false)
      text(font:style,size:size,weight:if it.level==2 {"bold"} else {"regular"},top-edge:size,bottom-edge:0pt,
        [#text(printed,font:if it.level==3 {hei} else {style})#if has(printed) {h(.7em)}#(if intro {[序言]} else {it.body})#if intro and not blind and (has(date) or has(fund)) {super("*")}])
    })
    if intro {counter(heading).update(0)}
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
    let n=if it.numbering==none {""} else {str(it.counter.get().first())}
    let english=row-value(if tab {tables-en} else {figures-en},n)
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
      let multi=not tab and has(n) and it.supplement==[图]
      let pzh=if multi {row-value(parts-zh,n)} else {""}
      let pen=if multi {row-value(parts-en,n)} else {""}
      if has(pzh) {text(font:serif,size:7.5pt,pzh);linebreak()}
      text(font:if tab {serif} else {hei},size:9pt,weight:if tab {"regular"} else {"bold"},[#it.supplement#if has(n) {h(.26em);n}#h(.55em)#it.body])
      if has(english) {linebreak();text(font:latin,size:9pt,[#(if tab {"Table "} else {"Fig."})#n #english#if has(pen) {[. #pen]}])}
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image): set block(above:16pt,below:16pt)
  show figure.where(kind:image): set place(clearance:16pt)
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
  let person=people.first(default:none)
  let corr=people.find(a=>has(m("corresponding")) and a.name==m("corresponding"))
  let info(a,detail,role)=if a!=none and (has(detail) or has(a.at("email",default:""))) {
    [#strong(role)#a.name#if has(detail) {[，#detail]}#if has(a.at("email",default:"")) {[；Email: #a.email]}]
  } else {[]}
  let biographies=if not blind {
    (info(person,m("first_bio"),[第一作者：]),if corr!=person {info(corr,m("corresponding_bio"),[通信作者：])} else {[]}).filter(has)
  } else {()}
  let article()={
    s("body")
    if not blind and has(s("acknowledgements")) {
      block(above:16pt,text(font:zh-kai,size:10.5pt,[致谢：#s("acknowledgements")]))
    }
    let bib=slots.at("bib_entries",default:())
    if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:15.6pt,below:9pt,text(font:hei,size:9pt,weight:"bold",[参考文献]))
      set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:18pt,leading:5.5pt,spacing:5.5pt,justify:true)
      let counterparts=rows("references_en")
      {slots.at("bib_manual",default:none)}; for (i,e) in bib.enumerate() {
        [#e.label#h(.55em)#e.body#if e.target!=none {label(e.target)}]
        let translation=if e.lang.starts-with("zh") and e.at("type",default:"")=="article-journal" {row-value(counterparts,str(i+1))} else {""}
        if has(translation) {linebreak();text(font:latin,translation)}
        parbreak()
      }
    }
    if biographies.len()>0 {
      block(above:16pt,{
        set text(font:serif,size:9pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
        biographies.join(linebreak())
      })
    }
  }
  show footnote.entry:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let administrative-foot()=if not blind {
    let notes=(date,fund).filter(has)
    if notes.len()>0 {
      block(above:0pt,below:0pt,footnote(numbering:(_)=>[],[#super("*") #notes.join(linebreak())]))
      counter(footnote).update(0)
    }
  }
  context {
    if measure(front,width:171mm).height < 22cm {
      place(top,scope:"parent",float:true,clearance:14pt,front)
      administrative-foot(); article()
    } else {
      set page(columns:1)
      administrative-foot(); front
      set page(columns:2)
      article()
    }
  }
  if has(s("appendix")) {{
      let ap-content=s("appendix")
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
}
