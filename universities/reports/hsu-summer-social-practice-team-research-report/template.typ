#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let body-size = 12pt
  let line = 22pt
  let gap = line - body-size
  let cn = (..zh-serif,..latin-serif).dedup()
  let hei = zh-sans
  let value(k)=meta.at(k,default:"")
  let sec(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()}else{meta.at("authors",default:())}
  let names=authors.map(a=>a.at("name",default:"")).filter(n=>n!="")
  let title=value("title")
  let official-title=if value("theme")!="" and value("destination")!="" {
    "‘"+value("theme")+"’——"+(if not blind and value("team")!="" {value("team")}else{"黄山学院"})+"赴"+value("destination")+"三下乡社会实践调研报告"
  } else {title}
  set document(title:if blind {title}else{official-title},author:names)
  let margins=(top:25.4mm,bottom:25.4mm,left:35mm,right:25mm)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  set text(font:cn,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set block(above:line,below:line)
  show figure.where(kind:image):set place(clearance:line)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):set figure.caption(separator:[：])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show table:set text(size:body-size,top-edge:body-size)
  show table:set par(first-line-indent:0pt,justify:false)
  let display-title(s,size)=align(center,text(font:hei,size:size,top-edge:size,weight:"bold",s))
  if official-title!="" {
    block(width:100%,{
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt,justify:false)
      v(1fr)
      display-title(official-title,22pt)
      v(line)
      if not blind {
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
        let member-line=authors.map(a=>{
          let n=a.at("name",default:"")
          let student-id=a.at("student_id",default:"")
          if n=="" {""}else if student-id!=""{n+" "+student-id}else{n}
        }).filter(n=>n!="").join("、")
        let members=(value("team"),member-line).filter(s=>s!="").join("　")
        let teacher=(if value("advisor")!="" {"指导教师："+value("advisor")}else{""},
          if value("unit")!=""{"所属单位："+value("unit")}else{""}).filter(s=>s!="").join("　")
        if members!="" {align(center,[实践团队：#members])}
        if teacher!="" {align(center,teacher)}
      }
      v(2fr)
      if value("cover-date")!="" {align(center,value("cover-date"))}
    })
    pagebreak(weak:true)
  }
  set page(paper:"a4",margin:margins,header:none,footer:context align(center,text(size:10.5pt,str(counter(page).get().first()))))
  let num(..numbers)={
    let ns=numbers.pos()
    if ns.len()==1 {numbering("一、",ns.first())}
    else {ns.map(str).join(".")}
  }
  set heading(numbering:num)
  show heading:it=>context {
    let level=it.level
    let size=if level==1 {16pt}else{14pt}
    let prefix=if it.numbering==none {[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(width:100%,sticky:true,above:if level==1 {line}else{line/2},below:if level==1 {line/2}else{line*0.3},{
      set par(first-line-indent:0pt,leading:line - size,spacing:line - size,justify:false)
      text(font:if level==1 {hei}else{cn},size:size,top-edge:size,weight:"bold",[#prefix#h(0.33em)#it.body])
    })
  }
  show outline.entry:entry=>context {
    let markers=query(<hsu-appendix-start>)
    if markers.len()>0 and entry.element.location().page()>=markers.first().location().page() {return []}
    set text(weight:if entry.level==1 {"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false)
    entry.indented(entry.prefix(),entry.inner())
  }
  context {
    if query(heading.where(outlined:true)).any(it=>it.level<=2) {
      block(width:100%,below:line,display-title([目录],16pt))
      outline(title:none,depth:2)
      pagebreak(weak:true)
    }
  }
  sec("body")
  if sec("appendix")!=[] {
    pagebreak(weak:true)
    [#metadata(none) <hsu-appendix-start>]
    block(width:100%,below:line,display-title([附录],16pt))
    let app = counter("hsu-appendix")
    show heading:it=>{
      app.step()
      context block(width:100%,sticky:true,above:line/2,below:gap,
        align(left,text(weight:"bold",[附录#app.display("1")：#it.body])))
    }
    if value("appendix-name")!="" {heading(outlined:false,numbering:none,value("appendix-name"))}
    sec("appendix")
  }
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(width:100%,above:line,below:line,sticky:true,display-title([参考文献],16pt))
    set par(first-line-indent:0pt,justify:false)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:gap,spacing:gap); slots.at("bib_manual", default: none)}
    if refs.len()>0 {
      for e in refs {
        // Keep ordinary entries together; unusually long source records can still flow.
        context {
          let entry=oni-bib-default(mode:"hanging",entries:(e,),leading:gap,entry-spacing:gap)
          block(width:100%,above:0pt,below:gap,breakable:measure(entry,width:150mm).height>140mm,entry)
        }
      }
    }
  }
}
